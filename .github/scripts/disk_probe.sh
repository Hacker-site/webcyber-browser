#!/usr/bin/env bash
# WEBCYBER Browser - runner resource probe.
#
# Measures what this machine offers (disk, CPU, RAM, OS, architecture) and compares
# it with Chromium's PUBLISHED minimums. It does NOT download Chromium source and it
# does NOT prove that Chromium can be built. A real build is a separate, later test.
#
# Usage: disk_probe.sh <label> <output-dir>
#   label       short name for this measurement, e.g. "before" or "after"
#   output-dir  directory that receives probe-<label>.json (created if missing)
#
# Appends a Markdown table to $GITHUB_STEP_SUMMARY when that variable is set.

set -u

LABEL="${1:-probe}"
OUTDIR="${2:-probe-results}"
mkdir -p "$OUTDIR"

# Chromium's published minimums (Android, Linux and Windows build guides).
DISK_MIN_GB=100
RAM_MIN_GB=8
RAM_RECOMMENDED_GB=16

WORKDIR="${GITHUB_WORKSPACE:-$PWD}"

json_escape() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

# ---- operating system and architecture -------------------------------------
OS_NAME="unknown"
if [ -r /etc/os-release ]; then
  OS_NAME="$(. /etc/os-release && printf '%s' "${PRETTY_NAME:-unknown}")"
fi
ARCH="$(uname -m)"
KERNEL="$(uname -r)"

# ---- CPU ---------------------------------------------------------------------
CPU_COUNT="$(nproc 2>/dev/null || echo 0)"
CPU_MODEL="$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | sed 's/.*: //')"
[ -z "$CPU_MODEL" ] && CPU_MODEL="unknown"

# ---- memory (reported by the kernel in kB) ---------------------------------
mem_kb() { awk -v k="$1" '$1==k":" {print $2}' /proc/meminfo 2>/dev/null; }
RAM_TOTAL_KB="$(mem_kb MemTotal)";         RAM_TOTAL_KB="${RAM_TOTAL_KB:-0}"
RAM_AVAIL_KB="$(mem_kb MemAvailable)";     RAM_AVAIL_KB="${RAM_AVAIL_KB:-0}"
SWAP_TOTAL_KB="$(mem_kb SwapTotal)";       SWAP_TOTAL_KB="${SWAP_TOTAL_KB:-0}"
# Round to one decimal GB using integer math (tenths of a GB).
tenths_gb() { echo $(( ($1 * 10) / 1048576 )); }
fmt_tenths() { printf '%d.%d' $(( $1 / 10 )) $(( $1 % 10 )); }
RAM_TOTAL_T="$(tenths_gb "$RAM_TOTAL_KB")"
RAM_AVAIL_T="$(tenths_gb "$RAM_AVAIL_KB")"
SWAP_TOTAL_T="$(tenths_gb "$SWAP_TOTAL_KB")"

# ---- disk -------------------------------------------------------------------
# Free space (whole GB, rounded down) of the filesystem that holds a given path.
avail_gb() { df -P -BG "$1" 2>/dev/null | awk 'NR==2 {gsub("G","",$4); print $4+0}'; }
WORK_AVAIL_GB="$(avail_gb "$WORKDIR")"; WORK_AVAIL_GB="${WORK_AVAIL_GB:-0}"

# Every real (non-virtual) filesystem, so an extra data volume is not missed.
# Fields: mount point, size GB, available GB, filesystem type.
# Only local block devices (source starts with /dev/) count: network or FUSE mounts
# can report huge, meaningless sizes.
MOUNT_ROWS="$(df -P -BG -x tmpfs -x devtmpfs -x squashfs -x overlay -x efivarfs 2>/dev/null \
  | awk 'NR>1 && $1 ~ /^\/dev\// {gsub("G","",$2); gsub("G","",$4); print $6"|"$2+0"|"$4+0}')"
BEST_AVAIL_GB=0
BEST_MOUNT="none"
MOUNTS_JSON=""
while IFS='|' read -r mnt size avail; do
  [ -z "$mnt" ] && continue
  [ "$avail" -gt "$BEST_AVAIL_GB" ] && { BEST_AVAIL_GB="$avail"; BEST_MOUNT="$mnt"; }
  MOUNTS_JSON="${MOUNTS_JSON}${MOUNTS_JSON:+,}{\"mount\":\"$(json_escape "$mnt")\",\"size_gb\":$size,\"available_gb\":$avail}"
done <<EOF
$MOUNT_ROWS
EOF

# ---- reachability of Chromium's build hosts (HEAD request only, no source) --
probe_host() {
  # curl prints 000 itself when the connection fails, so do not append a second one.
  local code
  code="$(curl -s -o /dev/null -I --max-time 15 -w '%{http_code}' "$1" 2>/dev/null || true)"
  echo "${code:-000}"
}
HTTP_GOOGLESOURCE="$(probe_host https://chromium.googlesource.com/)"
HTTP_STORAGE="$(probe_host https://storage.googleapis.com/)"

# ---- verdicts against Chromium's published minimums ------------------------
verdict() { if [ "$1" -ge "$2" ]; then echo PASS; else echo FAIL; fi; }

DISK_WORK_VERDICT="$(verdict "$WORK_AVAIL_GB" "$DISK_MIN_GB")"
DISK_BEST_VERDICT="$(verdict "$BEST_AVAIL_GB" "$DISK_MIN_GB")"
RAM_MIN_VERDICT="$(verdict "$RAM_TOTAL_T" $(( RAM_MIN_GB * 10 )))"
RAM_REC_VERDICT="$(verdict "$RAM_TOTAL_T" $(( RAM_RECOMMENDED_GB * 10 )))"
if [ "$ARCH" = "x86_64" ]; then ARCH_VERDICT=PASS; else ARCH_VERDICT=FAIL; fi

if [ "$DISK_WORK_VERDICT" = PASS ] && [ "$RAM_MIN_VERDICT" = PASS ] && [ "$ARCH_VERDICT" = PASS ]; then
  OVERALL="MEETS_PUBLISHED_MINIMUMS"
else
  OVERALL="BELOW_PUBLISHED_MINIMUMS"
fi

# ---- write JSON -------------------------------------------------------------
JSON="$OUTDIR/probe-$LABEL.json"
cat > "$JSON" <<EOF
{
  "label": "$(json_escape "$LABEL")",
  "timestamp_utc": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "runner_name": "$(json_escape "${RUNNER_NAME:-local}")",
  "runner_os_env": "$(json_escape "${RUNNER_OS:-unknown}")",
  "os": "$(json_escape "$OS_NAME")",
  "architecture": "$ARCH",
  "kernel": "$(json_escape "$KERNEL")",
  "cpu_count": $CPU_COUNT,
  "cpu_model": "$(json_escape "$CPU_MODEL")",
  "ram_total_gb": $(fmt_tenths "$RAM_TOTAL_T"),
  "ram_available_gb": $(fmt_tenths "$RAM_AVAIL_T"),
  "swap_total_gb": $(fmt_tenths "$SWAP_TOTAL_T"),
  "workspace_path": "$(json_escape "$WORKDIR")",
  "workspace_available_gb": $WORK_AVAIL_GB,
  "best_filesystem_mount": "$(json_escape "$BEST_MOUNT")",
  "best_filesystem_available_gb": $BEST_AVAIL_GB,
  "filesystems": [$MOUNTS_JSON],
  "chromium_googlesource_http": "$HTTP_GOOGLESOURCE",
  "storage_googleapis_http": "$HTTP_STORAGE",
  "thresholds": {
    "disk_min_gb": $DISK_MIN_GB,
    "ram_min_gb": $RAM_MIN_GB,
    "ram_recommended_gb": $RAM_RECOMMENDED_GB,
    "architecture": "x86_64"
  },
  "checks": {
    "disk_in_workspace": "$DISK_WORK_VERDICT",
    "disk_on_best_filesystem": "$DISK_BEST_VERDICT",
    "ram_minimum": "$RAM_MIN_VERDICT",
    "ram_recommended": "$RAM_REC_VERDICT",
    "architecture_x86_64": "$ARCH_VERDICT"
  },
  "overall": "$OVERALL",
  "note": "Compares published minimums only. Not a build test; Chromium source was not downloaded."
}
EOF

# ---- human-readable output --------------------------------------------------
echo "=== WEBCYBER runner probe: $LABEL ==="
echo "OS            : $OS_NAME ($ARCH, kernel $KERNEL)"
echo "CPU           : $CPU_COUNT x $CPU_MODEL"
echo "RAM total     : $(fmt_tenths "$RAM_TOTAL_T") GB  (available $(fmt_tenths "$RAM_AVAIL_T") GB, swap $(fmt_tenths "$SWAP_TOTAL_T") GB)"
echo "Workspace disk: ${WORK_AVAIL_GB} GB free at $WORKDIR"
echo "Best disk     : ${BEST_AVAIL_GB} GB free at $BEST_MOUNT"
echo "Hosts (HTTP)  : chromium.googlesource.com=$HTTP_GOOGLESOURCE storage.googleapis.com=$HTTP_STORAGE"
echo "Checks        : disk(workspace)=$DISK_WORK_VERDICT disk(best)=$DISK_BEST_VERDICT ram>=${RAM_MIN_GB}GB=$RAM_MIN_VERDICT ram>=${RAM_RECOMMENDED_GB}GB=$RAM_REC_VERDICT x86_64=$ARCH_VERDICT"
echo "Overall       : $OVERALL (published minimums only; NOT a build test)"
echo "--- df -h ---"
df -h 2>/dev/null | grep -vE 'tmpfs|devtmpfs|squashfs' || true

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo "### Runner probe: $LABEL"
    echo
    echo "| Measurement | Value |"
    echo "| --- | --- |"
    echo "| Operating system | $OS_NAME |"
    echo "| Architecture | $ARCH |"
    echo "| CPU | $CPU_COUNT x $CPU_MODEL |"
    echo "| RAM total / available | $(fmt_tenths "$RAM_TOTAL_T") GB / $(fmt_tenths "$RAM_AVAIL_T") GB |"
    echo "| Swap | $(fmt_tenths "$SWAP_TOTAL_T") GB |"
    echo "| Free disk where the repository is checked out | ${WORK_AVAIL_GB} GB |"
    echo "| Largest free disk on any filesystem | ${BEST_AVAIL_GB} GB at \`$BEST_MOUNT\` |"
    echo "| chromium.googlesource.com / storage.googleapis.com (HTTP) | $HTTP_GOOGLESOURCE / $HTTP_STORAGE |"
    echo
    echo "| Check against Chromium's published minimum | Result |"
    echo "| --- | --- |"
    echo "| Free disk in workspace >= ${DISK_MIN_GB} GB | $DISK_WORK_VERDICT |"
    echo "| Free disk on best filesystem >= ${DISK_MIN_GB} GB | $DISK_BEST_VERDICT |"
    echo "| RAM >= ${RAM_MIN_GB} GB | $RAM_MIN_VERDICT |"
    echo "| RAM >= ${RAM_RECOMMENDED_GB} GB (recommended) | $RAM_REC_VERDICT |"
    echo "| Architecture is x86_64 | $ARCH_VERDICT |"
    echo
    echo "**Overall: $OVERALL.** This compares published minimums only. Chromium source was not downloaded and no build was attempted, so this does not show that Chromium can be built."
    echo
  } >> "$GITHUB_STEP_SUMMARY"
fi

exit 0
