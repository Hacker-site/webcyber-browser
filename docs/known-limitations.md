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
| Free runner disk vs requirement | Measured on run #1 (2026-12-23): 86 GB free as delivered, 116 GB after removing preinstalled tools. That is only about 16 GB above the 100 GB minimum, and Chromium source plus build output may need more than that. **Not proven** | Measured; build outcome unknown |
| Oracle Always Free | 2 ARM CPU, 12 GB RAM, 200 GB disk, but ARM, and Android builds need x86-64 | Published (Oracle) |
| Owner's hardware | The owner has no x86-64 computer with 16 GB RAM and 100 GB free disk | Stated by owner, 2026-12-22 |
| Full build time on a 4-CPU machine | 12 to 30 hours for a first build | Estimate |

**Consequence:** the probe shows a free runner can reach Chromium's published disk, RAM and architecture minimums, with little disk headroom. It does not show that a build fits or finishes: a first build on 4 CPUs is estimated at 12 to 30 hours, a job is cut off after 6 hours, and the repository cache is limited to 10 GB. Whether build progress can be carried between jobs within free limits is the open question for Stage 3.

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
- The runner's operating system is Ubuntu 26.04. Chromium's guide names Ubuntu (infrastructure on 22.04) as the main platform. Whether Chromium's dependency installer supports 26.04 is unverified; a container with a supported Ubuntu version may be needed (Estimate).
- The run showed a warning that some actions use the deprecated Node.js 20. It did not fail the run. The action versions in the workflow should be updated later.

The probe compares published minimums only. **A passing probe does not mean Chromium can be built.**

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
