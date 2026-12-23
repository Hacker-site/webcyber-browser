# WEBCYBER Browser

A planned multi-platform web browser built on the genuine Chromium engine, with a dark navy and neon green/blue interface, built-in ad and tracker blocking, a privacy dashboard and an AI smart-search panel.

> **Current status: Stage 2 of 13 (repository scaffold). No browser exists yet.**
> Nothing in this repository has been compiled. There is no APK, installer or package. A real Chromium build has not been attempted, and it is not yet known whether one fits on free infrastructure.

## What is real today

| Item | State |
| --- | --- |
| Folder structure and documents | Created (Stage 2) |
| `Disk probe` GitHub Actions workflow | Written. Run it to measure a free runner (see [docs/setup.md](docs/setup.md)) |
| Chromium build | Not started |
| Any browser feature | Not started. See [docs/feature-status.md](docs/feature-status.md) |

## Plan in one paragraph

Pin one stable Chromium release, keep WEBCYBER as a small set of patches plus new source files on top of it, and build **Android first**, then Windows, then Linux. Android WebView is not used. The AI search backend runs separately and holds the API keys; the browser never contains them. Details: [docs/architecture.md](docs/architecture.md).

## Documents

| File | Purpose |
| --- | --- |
| [docs/architecture.md](docs/architecture.md) | How the pieces fit together |
| [docs/security.md](docs/security.md) | Security rules and secrets handling |
| [docs/feature-status.md](docs/feature-status.md) | Status of every feature (honest, evidence-based) |
| [docs/known-limitations.md](docs/known-limitations.md) | What is unproven, restricted or unsupported |
| [docs/setup.md](docs/setup.md) | How to run the probe and set up a build machine |
| [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) | Licences and attributions |

## Rules this project follows

- Features are listed as TESTED only after an automated test has actually passed.
- No build logs, test results, screenshots or APK files are invented.
- No secrets (API keys, passwords, tokens, signing keys) are committed.
- No paid service is started without the owner's approval.

## Licence

WEBCYBER's own source code is under the BSD 3-Clause licence (see [LICENSE](LICENSE)). This is a provisional choice that the owner can change before the first release. Chromium and other third-party components keep their own licences; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
