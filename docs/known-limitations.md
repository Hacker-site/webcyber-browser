# Known limitations

Last updated: 2026-12-22 (Stage 2). Entries marked **Published** come from official documentation read during Stage 1. Entries marked **Estimate** are engineering judgement and must be replaced by measurements.

## Build feasibility (the main open problem)

| Item | Detail | Basis |
| --- | --- | --- |
| Chromium build minimum | x86-64, at least 8 GB RAM (more than 16 GB recommended), at least 100 GB free disk | Published (Chromium Android, Linux and Windows build guides) |
| Android build host | x86-64 Linux only; building on Windows or Mac is not supported | Published |
| GitHub free standard runner | Public repository: 4 CPU, 16 GB RAM, 14 GB SSD. Private: 2 CPU, 8 GB RAM | Published (GitHub runner reference) |
| GitHub job limits | 6 hours per job, 10 GB cache per repository | Published (GitHub Actions limits) |
| GitHub usage terms | Actions may be used only for producing, testing, deploying or publishing the repository's project, and must not place a disproportionate burden on GitHub | Published (GitHub additional product terms) |
| Free runner disk vs requirement | 14 GB listed against 100 GB needed. A build may still be possible only by freeing preinstalled tools and using the extra disk volume; **not proven** | Published figures; outcome unknown |
| Oracle Always Free | 2 ARM CPU, 12 GB RAM, 200 GB disk, but ARM, and Android builds need x86-64 | Published (Oracle) |
| Owner's hardware | The owner has no x86-64 computer with 16 GB RAM and 100 GB free disk | Stated by owner, 2026-12-22 |
| Full build time on a 4-CPU machine | 12 to 30 hours for a first build | Estimate |

**Consequence:** until the disk probe has run and a build test is done, it is not known whether WEBCYBER can be built for free. Possible outcomes and next steps are in the probe results below.

## Disk-probe results

Not run yet. After running the workflow (see [setup.md](setup.md)), record here, copied from the real run summary:

| Measurement | Before cleanup | After cleanup |
| --- | --- | --- |
| Free disk where the repository is checked out | | |
| Largest free disk on any filesystem | | |
| CPU count | | |
| RAM total | | |
| Operating system and architecture | | |
| Run link and date | | |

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
