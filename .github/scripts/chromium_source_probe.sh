#!/usr/bin/env bash
# WEBCYBER Browser - Stage 3 Chromium source probe.
#
# Measures how much DISK and TIME it takes to fetch Chromium's Android source
# without history, install its Linux build dependencies and run its download hooks.
# It does NOT build Chromium and it does NOT prove a build will succeed.
#
# Notes on what is measured:
#   - `fetch` downloads the current tip of Chromium's main branch, not a release tag.
#     That is enough to measure size and time. A pinned release is chosen later.
#   - "disk used" for a phase = free disk before minus free disk after.
#
# Usage:  chromium_source_probe.sh run      run all phases, record results
#         chromium_source_probe.sh report   print the results table (safe to run after a timeout)
#
# Environment (all optional):
#   WORK_DIR         where Chromium is checked out   (default $HOME/chromium-work)
#   RESULTS_DIR      where results are written       (default ./source-probe-results)
#   DEPOT_TOOLS_DIR  where depot_tools lives         (default $HOME/depot_tools)
#   STOP_AFTER_FETCH set to 1 to skip dependency install and hooks
#   BUILD_ANDROID    set to 1 to ALSO run a time-boxed Android build after the hooks
#                    (arguments come from build/args/android.gn in this repository).
#                    The build is stopped after BUILD_MINUTES (default 310) so the job
#                    ends before GitHub's 6-hour limit. A stopped build is a normal,
#                    useful result: it shows how far the build got and how much disk it used.
#   BUILD_MINUTES    minutes allowed for the build phase (default 310)
#   BUILD_LOG        full build log path (default $HOME/ninja_full.log, kept out of artifacts)
#   APK_DIR          where a finished APK is copied (default ./build-output)

set -u

MODE="${1:-run}"
WORK="${WORK_DIR:-$HOME/chromium-work}"
RESULTS="${RESULTS_DIR:-$PWD/source-probe-results}"
DEPOT="${DEPOT_TOOLS_DIR:-$HOME/depot_tools}"
PHASES="$RESULTS/phases.tsv"
LOGS="$RESULTS/logs"
REPO_ROOT="$PWD"
BUILD_LOG="${BUILD_LOG:-$HOME/ninja_full.log}"
APK_DIR="${APK_DIR:-$PWD/build-output}"
BUILD_MINUTES="${BUILD_MINUTES:-310}"
PROGRESS="$RESULTS/build_progress.tsv"
mkdir -p "$RESULTS" "$LOGS" "$WORK"
export WORK DEPOT BUILD_LOG

# Whole GB free on the filesystem holding a path.
free_gb() { df -P -BG "${1:-/}" 2>/dev/null | awk 'NR==2 {gsub("G","",$4); print $4+0}'; }

# last_status <phase> -> status word recorded for that phase, or "none"
last_status() { awk -F'\t' -v p="$1" '$1==p {s=$2} END {print s ? s : "none"}' "$PHASES" 2>/dev/null; }

# run_phase <name> <timeout-minutes> <shell command string>
run_phase() {
  local name="$1" tmo="$2" cmd="$3"
  local free0 free1 t0 t1 rc status full
  full="$(mktemp)"
  free0="$(free_gb "$WORK")"
  t0="$(date +%s)"
  echo "::group::Phase: $name (limit ${tmo} min, free disk ${free0} GB)"
  if [ "$name" = "build" ]; then
    # Ask the build to stop cleanly (Ctrl-C) when time is up; force-kill 3 minutes later.
    timeout --signal=INT --kill-after=3m "${tmo}m" bash -c "$cmd" 2>&1 | tee "$full"
  else
    timeout "${tmo}m" bash -c "$cmd" 2>&1 | tee "$full"
  fi
  rc="${PIPESTATUS[0]}"
  echo "::endgroup::"
  t1="$(date +%s)"
  free1="$(free_gb "$WORK")"
  case "$rc" in
    0)   status="ok" ;;
    124) status="timeout" ;;
    *)   status="failed($rc)" ;;
  esac
  tail -n 300 "$full" > "$LOGS/$name.tail.log"
  rm -f "$full"
  printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$status" "$(( t1 - t0 ))" "$(( free0 - free1 ))" "$free1" >> "$PHASES"
  echo "Phase $name: $status, $(( (t1 - t0) / 60 )) min, disk used $(( free0 - free1 )) GB, free now ${free1} GB"
}

run_all() {
  : > "$PHASES"
  echo "start_free_gb=$(free_gb "$WORK")" > "$RESULTS/start.txt"

  run_phase depot_tools 10 \
    'if [ -d "$DEPOT/.git" ]; then echo "depot_tools already present"; else git clone --depth 1 https://chromium.googlesource.com/chromium/tools/depot_tools.git "$DEPOT"; fi'
  if [ "$(last_status depot_tools)" != "ok" ]; then echo "depot_tools failed; stopping."; return; fi
  export PATH="$DEPOT:$PATH"

  # Informational only: which stable version would be pinned later. A failure here is harmless.
  run_phase stable_version 2 \
    'curl -fsS --max-time 30 "https://chromiumdash.appspot.com/fetch_releases?channel=Stable&platform=Android&num=1" | python3 -c "import sys,json; print(\"STABLE_VERSION=\" + json.load(sys.stdin)[0][\"version\"])"'

  run_phase fetch 200 \
    'cd "$WORK" && fetch --nohooks --no-history android'
  if [ "$(last_status fetch)" != "ok" ]; then echo "fetch did not finish; stopping."; return; fi

  if [ "${STOP_AFTER_FETCH:-0}" = "1" ]; then echo "STOP_AFTER_FETCH set; skipping deps and hooks."; return; fi

  run_phase build_deps 30 \
    'cd "$WORK" && sudo -E env "PATH=$PATH" ./src/build/install-build-deps.sh --android --no-prompt --no-chromeos-fonts'

  run_phase hooks 60 \
    'cd "$WORK" && gclient runhooks'

  if [ "${BUILD_ANDROID:-0}" = "1" ]; then
    if [ "$(last_status hooks)" != "ok" ]; then echo "hooks did not finish; skipping build."; return; fi
    run_build
  fi
}

# Sample free disk and the build's progress counter every 5 minutes while the build runs.
monitor_build() {
  local t0 now elapsed prog
  t0="$(date +%s)"
  while true; do
    now="$(date +%s)"; elapsed=$(( (now - t0) / 60 ))
    prog="$(tail -c 100000 "$BUILD_LOG" 2>/dev/null | grep -oE '\[[0-9]+/[0-9]+\]' | tail -n 1 | tr -d '[]' | tr '/' '\t')"
    printf '%s\t%s\t%s\n' "$elapsed" "$(free_gb "$WORK")" "${prog:-$(printf '0\t0')}" >> "$PROGRESS"
    sleep 300
  done
}

run_build() {
  : > "$BUILD_LOG"; : > "$PROGRESS"
  run_phase gn_gen 10 \
    'cd "$WORK/src" && mkdir -p out/Default && cp "'"$REPO_ROOT"'/build/args/android.gn" out/Default/args.gn && gn gen out/Default'
  if [ "$(last_status gn_gen)" != "ok" ]; then echo "gn gen failed; skipping build."; return; fi

  monitor_build & local mon=$!
  # Only a sample of the build output goes to the job log (the full log is far too long to read).
  run_phase build "$BUILD_MINUTES" \
    'set -o pipefail; cd "$WORK/src" && autoninja -C out/Default chrome_public_apk 2>&1 | tee "$BUILD_LOG" | awk '"'"'(NR%200==1 || /FAILED|error:/) {print; fflush()}'"'"
  kill "$mon" 2>/dev/null; wait "$mon" 2>/dev/null

  # One last sample, then collect what the build left behind.
  local last outgb apk
  last="$(grep -oE '\[[0-9]+/[0-9]+\]' "$BUILD_LOG" 2>/dev/null | tail -n 1)"
  outgb="$(du -sBG "$WORK/src/out/Default" 2>/dev/null | awk '{gsub("G","",$1); print $1+0}')"
  mkdir -p "$APK_DIR"
  apk="$(find "$WORK/src/out/Default/apks" -maxdepth 1 -name '*.apk' -size +1M 2>/dev/null | head -n 3)"
  [ -n "$apk" ] && cp $apk "$APK_DIR"/ 2>/dev/null
  {
    echo "last_progress=${last:-none}"
    echo "out_dir_gb=${outgb:-unknown}"
    echo "apk_found=$([ -n "$apk" ] && ls "$APK_DIR" | tr '\n' ' ' || echo none)"
  } > "$RESULTS/build_summary.txt"
}

report() {
  [ -s "$PHASES" ] || { echo "No phases recorded."; return; }
  local start total_s last_free
  start="$(sed -n 's/^start_free_gb=//p' "$RESULTS/start.txt" 2>/dev/null)"
  total_s="$(awk -F'\t' '{t+=$3} END {print t+0}' "$PHASES")"
  last_free="$(awk -F'\t' 'END {print $5}' "$PHASES")"
  local stable
  stable="$(sed -n 's/^STABLE_VERSION=//p' "$LOGS/stable_version.tail.log" 2>/dev/null | tail -n 1)"

  {
    echo "### Chromium source probe"
    echo
    echo "| Phase | Result | Time (min) | Disk used (GB) | Free disk after (GB) |"
    echo "| --- | --- | --- | --- | --- |"
    awk -F'\t' '{printf "| %s | %s | %.1f | %s | %s |\n", $1, $2, $3/60, $4, $5}' "$PHASES"
    echo
    echo "| Summary | Value |"
    echo "| --- | --- |"
    echo "| Free disk at start | ${start:-unknown} GB |"
    echo "| Free disk now | ${last_free:-unknown} GB |"
    echo "| Total time of recorded phases | $(awk -v s="$total_s" 'BEGIN {printf "%.1f", s/60}') min |"
    echo "| Current stable Chromium for Android (informational) | ${stable:-not retrieved} |"
    echo
    if [ -s "$RESULTS/build_summary.txt" ] || [ "$(last_status build)" != "none" ]; then
      local last outgb apk
      last="$(sed -n 's/^last_progress=//p' "$RESULTS/build_summary.txt" 2>/dev/null)"
      outgb="$(sed -n 's/^out_dir_gb=//p' "$RESULTS/build_summary.txt" 2>/dev/null)"
      apk="$(sed -n 's/^apk_found=//p' "$RESULTS/build_summary.txt" 2>/dev/null)"
      echo "#### Android build (time-boxed test)"
      echo
      echo "| Build measurement | Value |"
      echo "| --- | --- |"
      echo "| Build phase result | $(last_status build) |"
      echo "| Last progress counter (done/total build steps) | ${last:-not recorded} |"
      echo "| Size of build output folder | ${outgb:-unknown} GB |"
      echo "| Smallest free disk seen during build | $(awk -F'\t' 'NR==1 || $2<m {m=$2} END {print m+0}' "$PROGRESS" 2>/dev/null) GB |"
      echo "| APK produced | ${apk:-none} |"
      echo "| Rough projection of total build time on this runner | $(awk -F'\t' '$3>0 {if (!n) {n=1; t0=$1; d0=$3} t1=$1; d1=$3; m=$4} END {if (n && t1>t0 && d1>d0) printf "about %.0f min (very rough: early build steps are not representative)", m/((d1-d0)/(t1-t0)); else print "not enough samples"}' "$PROGRESS" 2>/dev/null) |"
      echo
      echo "Build progress samples (minutes since build start, free GB, steps done, steps total):"
      echo
      echo '```'
      awk 'NR%6==1' "$PROGRESS" 2>/dev/null | head -n 40
      echo '```'
      echo
      echo "**This is a test build, not a release.** It is built from the tip of Chromium's main branch and signed with a test key. A stopped build (timeout) is a normal result and not a failure of the test. If the build did not finish, Chromium is not yet shown to build on a free runner."
      echo
    else
      echo "**This is a download-size and time test only.** The checkout is the tip of Chromium's main branch, not a release. No build was attempted, so this does not show that Chromium can be built. The free disk remaining is what would be left for build output."
      echo
    fi
  } | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
}

case "$MODE" in
  run)    run_all ;;
  report) report ;;
  *)      echo "usage: $0 run|report" >&2; exit 2 ;;
esac
exit 0
