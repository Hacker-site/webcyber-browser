# Known limitations

Last updated: 2026-12-23 (Stage 2). Entries marked **Published** come from official documentation read during Stage 1. Entries marked **Estimate** are engineering judgement and must be replaced by measurements.

## Build feasibility (the main open problem)

| Item | Detail | Basis |
| --- | --- | --- |
| Chromium build minimum | x86-64, at least 8 GB RAM (more than 16 GB recommended), at least 100 GB free disk | Published (Chromium Android, Linux and Windows build guides) |
| Android build host | x86-64 Linux only; building on Windows or Mac is not supported | Published |
| GitHub free standard runner | Public repository: 4 CPU, 16 GB RAM, 14 GB SSD listed. Private: 2 CPU, 8 GB RAM. **The measured disk was larger than the listed 14 GB** (see probe results) | Published (GitHub runner reference); disk figure contradicted by measurement |
| GitHub job limits | 6 hours per job, 10 GB cache per repository | Published (GitHub Actions limits) |
| GitHub usage terms | Actions may be used only for producing, testing, deploying or publishing the repository's project, and must not place a disproportionate burden on GitHub | Published (GitHub additional product terms) |
| Free runner disk vs requirement | Measured: 116 GB free after cleanup in the Disk probe, but only 90 GB at the start of Chromium source probe run #2 on the same cleanup. The free space varies between runs. After source, dependencies and hooks, 43 GB remained. Whether a build fits in that is **not proven** | Measured; build outcome unknown |
| Oracle Always Free | 2 ARM CPU, 12 GB RAM, 200 GB disk, but ARM, and Android builds need x86-64 | Published (Oracle) |
| Owner's hardware | The owner has no x86-64 computer with 16 GB RAM and 100 GB free disk | Stated by owner, 2026-12-22 |
| Full build time on a 4-CPU machine | 12 to 30 hours for a first build | Estimate |

**Consequence:** a free runner can download Chromium's Android source and run its dependency and hook steps in about 9 minutes, leaving about 43 GB of disk (Chromium source probe, run #2). That is not a build. The size of the build output, the build time on 4 CPUs (estimated 12 to 30 hours), the 6-hour job limit and the 10 GB cache limit are still unresolved. Whether build progress can be carried between jobs within free limits is the open question for the next test.

## Disk-probe results

Source: GitHub Actions run "Disk probe #1", started manually on 2026-12-23, commit `567c7e4`, runner label `ubuntu-latest`, public repository. Job succeeded in 2 minutes 20 seconds. Numbers are copied from the run's Summary page.

| Measurement | Before cleanup | After cleanup |
| --- | --- | --- |
| Free disk where the repository is checked out | 86 GB | 116 GB |
| Largest free disk on any filesystem | 86 GB at `/` | 116 GB at `/` |
| CPU | 4 x AMD EPYC 7763 64-Core Processor | same |
| RAM total / available | 15.6 GB / 14.3 GB | same |
| Swap | 2.9 GB | same |
| Operating system and architecture | Ubuntu 26.04.1 LTS, x86_64 | same |
| chromium.googlesource.com / storage.googleapis.com (HTTP status) | 200 / 400 | 200 / 400 |

Checks against Chromium's published minimums:

| Check | Before | After |
| --- | --- | --- |
| Free disk >= 100 GB | FAIL | PASS |
| RAM >= 8 GB | PASS | PASS |
| RAM >= 16 GB (recommended) | FAIL | FAIL |
| Architecture x86_64 | PASS | PASS |

Reading the results:

- A "16 GB" runner reports 15.6 GB to the kernel, so the strict 16 GB check fails by rounding. In practice the runner is the 16 GB class.
- Both hosts answered, so Chromium's source and storage servers are reachable from the runner. A 400 from the storage host's root address is a normal reply and not a block.
- The runner's operating system is Ubuntu 26.04. Chromium's guide names Ubuntu (infrastructure on 22.04) as the main platform. Chromium's dependency installer exited with status 0 on 26.04 in run #2 (see the source probe results below). Its log has not been reviewed, and a successful build is the real proof.
- The run showed a warning that some actions use the deprecated Node.js 20. It did not fail the run. The action versions in the workflow should be updated later.

The probe compares published minimums only. **A passing probe does not mean Chromium can be built.**

## Chromium source probe results

Source: GitHub Actions workflow "Chromium source probe", 2026-12-23, public repository, runner `ubuntu-latest` (Ubuntu 26.04, 4 CPU, 15.6 GB RAM). Numbers are copied from the run Summary pages. Run #1 was started with the "Only download the source" option ticked by mistake, so it measured the fetch only. Run #2 (commit `25f6618`) ran all five phases.

| Phase | Result | Time (min) | Disk used (GB) | Free disk after (GB) |
| --- | --- | --- | --- | --- |
| depot_tools | ok | 0.0 | 0 | 90 |
| stable_version | ok | 0.0 | 0 | 90 |
| fetch (no history, Android) | ok | 7.4 | 44 | 46 |
| build_deps | ok | 1.0 | 1 | 45 |
| hooks | ok | 0.2 | 2 | 43 |

Run #1, fetch only: 8.6 minutes, 44 GB used, free disk 116 GB before and 72 GB after.

What this shows:

- Source, dependencies and hooks together used 47 GB in run #2 and took about 9 minutes. That is much faster than the earlier estimate of 30 minutes or more for the download.
- 43 GB of free disk remained for build output. The size of an Android arm64 build output was not measured. It may not fit in 43 GB (Estimate; to be measured).
- Starting free disk was 116 GB in the Disk probe and run #1, but 90 GB in run #2. Do not plan on the larger figure.
- "ok" means the command exited with status 0. The log tails are in the run's artifact `chromium-source-probe-results`; they have not been reviewed here.
- The checkout is the tip of Chromium's main branch, not a release. The release dashboard reported Android stable 159.0.8154.112 (informational, not yet pinned).
- No build was attempted. These results do not show that Chromium can be built.


## Product limitations

| Area | Limitation |
| --- | --- |
| Extensions | Not available in standard Chromium for Android (Estimate; to confirm) |
| Google sign-in and Sync | Restricted for third-party Chromium builds (Published) |
| Phishing and malware protection | Safe Browsing is free for non-commercial use only, and forks need their own key. Mechanism unresolved |
| Protected video and some codecs | Separate licensing; some streaming sites may not play (Estimate) |
| AI search | Depends on free API tiers that can change, run out or use submitted data to improve provider products. Not unlimited, not permanently free |
| Google Custom Search JSON API | Shuts down 1 January 2027 (Published); will not be used |
| Ad blocking | Cannot block everything; some sites break or work around blockers |
| Updates | Chromium releases every two weeks; each security release means rebuilding. A fork that falls behind becomes unsafe |
| VPN, encrypted sync | Optional; need servers; not planned for early stages |
| Windows installer | Unsigned installers show warnings; code-signing certificates usually cost money (Estimate) |
| Android installation | Developer verification rules are rolling out (began 30 September 2026 in three countries, wider in 2027) (Published) |
