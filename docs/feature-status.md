# Feature status

Last updated: 2026-12-23 (Stage 3 source probe).

## Status meanings

| Status | Meaning |
| --- | --- |
| NOT STARTED | No work done |
| IN DEVELOPMENT | Being built |
| IMPLEMENTED | Code exists but no passing test yet |
| TESTED | An actual test passed (evidence recorded) |
| BLOCKED | Cannot proceed; reason recorded |
| NOT SUPPORTED | Cannot be done here; reason recorded |

A feature becomes **TESTED** only after a real test passes. The Evidence column must then name the test.

## Project infrastructure

| Item | Status | Evidence / note |
| --- | --- | --- |
| Folder structure, documents | IMPLEMENTED | Created in Stage 2. Not a code feature, nothing to test |
| Probe script `.github/scripts/disk_probe.sh` | TESTED | Ran in the author's cloud workspace on 2026-12-22, and on a GitHub runner in Disk probe run #1 on 2026-12-23. Produced the expected before and after results |
| Disk-probe workflow | TESTED | Disk probe run #1 on 2026-12-23 succeeded (2 min 33 s). Results in [known-limitations.md](known-limitations.md) |
| Chromium source probe (script and workflow) | TESTED | Run #2 on GitHub, 2026-12-23: all five phases exited with status 0 (source 44 GB, about 9 minutes in total). Log tails not yet reviewed. Results in [known-limitations.md](known-limitations.md) |
| Android build probe (workflow `chromium-build-probe.yml`, arguments `build/args/android.gn`) | IMPLEMENTED | Script logic checked locally with stand-in tools only (build success, time limit, build failure, gn failure). **Not run on GitHub yet**; the real build commands and GN arguments are unproven |
| Chromium build on any machine | NOT STARTED | Stage 3. Blocked on finding a build machine |

## Browser features

All items below are **NOT STARTED** unless a note says otherwise.

### A. Navigation

| Feature | Status | Note |
| --- | --- | --- |
| Address bar and URL loading | NOT STARTED | |
| Search suggestions | NOT STARTED | Provider terms to be checked |
| Google and Bing search, custom engines | NOT STARTED | |
| Back, forward, reload | NOT STARTED | |
| Homepage customisation | NOT STARTED | |
| HTTPS-first behaviour | NOT STARTED | |

### B. Tabs

| Feature | Status | Note |
| --- | --- | --- |
| Multiple tabs, switching, closing | NOT STARTED | |
| Tab groups, pinned tabs | NOT STARTED | Support to be confirmed on Android |
| Session restoration, crash recovery | NOT STARTED | |

### C. Bookmarks and history

| Feature | Status | Note |
| --- | --- | --- |
| Bookmarks, folders, search | NOT STARTED | |
| History, clear history | NOT STARTED | |
| Import and export | NOT STARTED | |

### D. Privacy

| Feature | Status | Note |
| --- | --- | --- |
| Incognito with isolated storage | NOT STARTED | |
| Clear browsing data | NOT STARTED | |
| Cookie controls, site permissions | NOT STARTED | |
| Tracking protection | NOT STARTED | |
| Privacy dashboard | NOT STARTED | |

### E. Ad and tracker blocking

| Feature | Status | Note |
| --- | --- | --- |
| Filter-list blocking | NOT STARTED | EasyList licence terms apply |
| Custom blocklists, allowlist, per-site controls | NOT STARTED | |
| Filter-list updates | NOT STARTED | |

### F. Downloads

| Feature | Status | Note |
| --- | --- | --- |
| Download manager, progress, history | NOT STARTED | |
| Pause and resume | NOT STARTED | |
| Safe download handling | NOT STARTED | |

### G. Security

| Feature | Status | Note |
| --- | --- | --- |
| HTTPS indicators, security warnings | NOT STARTED | |
| Phishing and malware protection | BLOCKED | Mechanism unresolved: Safe Browsing terms and fork access. See [security.md](security.md) |
| Permission management | NOT STARTED | |
| Safe external link handling | NOT STARTED | |

### H. AI smart search

| Feature | Status | Note |
| --- | --- | --- |
| Backend with server-held keys | NOT STARTED | |
| Hindi and English questions | NOT STARTED | |
| Cited, current answers | NOT STARTED | |
| Page summary and Q&A | NOT STARTED | |
| AI privacy setting | NOT STARTED | |
| Error and rate-limit handling | NOT STARTED | |

### I. Advanced features

| Feature | Status | Note |
| --- | --- | --- |
| Voice search | NOT STARTED | May depend on Google services |
| QR scanning | NOT STARTED | |
| Screenshot, full-page screenshot | NOT STARTED | |
| Reader mode | NOT STARTED | |
| Hindi-English translation | NOT STARTED | |
| Desktop site mode (Android) | NOT STARTED | |
| Popup blocking | NOT STARTED | |
| Developer tools | NOT STARTED | |
| Browser updates | NOT STARTED | |
| Extensions | NOT STARTED | Expected to be NOT SUPPORTED on Android; to be confirmed |
| Encrypted sync | NOT STARTED | Optional, needs a server |
| VPN | NOT STARTED | Optional; will not be faked with a plain proxy |

### Platforms

| Platform | Status | Note |
| --- | --- | --- |
| Android APK | NOT STARTED | No APK exists |
| Windows installer | NOT STARTED | No installer exists |
| Linux package | NOT STARTED | No package exists |
