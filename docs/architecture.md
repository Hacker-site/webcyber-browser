# Architecture

Status: **design only**. Nothing described here is built yet. Statuses of individual features are in [feature-status.md](feature-status.md).

## Principle

WEBCYBER is a thin layer on top of an official Chromium release: a small set of patches and new source files, not a copy of the whole Chromium source tree. This keeps the repository small and makes it practical to follow Chromium's frequent security releases (Chrome moved to a two-week release cycle in 2026).

Android WebView is **not** used and is never described as full Chromium integration. The Android app is built from Chromium's own `chrome_public_apk` target.

## Layers

```
WEBCYBER interface        Android: Java/Kotlin screens    Desktop: C++ and WebUI
        |
WEBCYBER features         ad/tracker blocking, privacy dashboard, search engine choice, AI panel
        |                                   \
Chromium browser layer    tabs, history,       -> AI backend (separate service, holds API keys)
        |                 downloads, settings        |
Chromium engine           Blink, V8, network stack, sandbox      search API + AI model API
```

Only the top two layers are WEBCYBER's work. The Chromium layers are reused unmodified wherever possible, because Chromium's sandbox, site isolation and certificate validation are the main security foundation.

## Platform strategy

| Platform | Build target | Interface | Build machine |
| --- | --- | --- | --- |
| Android (Phase A) | `chrome_public_apk`, `arm64` first | Java/Kotlin on Chromium's Android UI | x86-64 Linux only |
| Windows (Phase B) | `chrome` desktop target | C++ views and WebUI pages | Windows 10+, Visual Studio, Windows SDK |
| Linux (Phase C) | `chrome` desktop target | C++ views and WebUI pages | x86-64 Linux, Ubuntu recommended |

An Android APK does not run as a desktop browser. Windows and Linux are separate builds sharing feature code where possible.

## Components

| Component | Responsibility | Location |
| --- | --- | --- |
| Patches | Minimal edits to Chromium files (branding, hooks) | `patches/` |
| Browser features | Ad/tracker blocking, privacy settings, search engines | `src/webcyber/browser/` |
| Android UI | Android screens and resources | `src/webcyber/android/` |
| Desktop UI | Windows and Linux UI | `src/webcyber/desktop/` |
| Resources | Logo, icons, colours, strings (English and Hindi) | `src/webcyber/resources/` |
| AI backend | Receives questions, calls search and AI APIs, returns cited answers | `backend/` |
| Filter lists | List sources and update configuration | `filters/` |
| Build | GN argument files and scripts | `build/` |
| Tests | Unit, browser and device tests | `tests/` |

## AI backend

- A small serverless service (planned: Cloudflare Workers free plan) sits between the browser and the providers.
- API keys exist only as secrets in that service. The browser contains no provider keys.
- The browser sends nothing about browsing to the backend unless the user turns on AI features and consents to each kind of data shared (for example, the text of the current page).
- The service rate-limits requests, caches where allowed, and returns clear errors when a provider's free limit is reached.
- Search results and AI-written explanations are shown separately, with source links.
- Providers are swappable. Free tiers can change or end; nothing here is promised as unlimited or permanently free.

## Build and release

1. Pin one Chromium release in `CHROMIUM_VERSION`.
2. Fetch source on a suitable build machine and apply `patches/`.
3. Generate build files from `build/args/<platform>.gn`.
4. Build, run tests, package.

Where the build runs is an open question: see [known-limitations.md](known-limitations.md).

## Decisions still open

- Where a full Chromium build can run for free, or at all.
- Whether to use `adblock-rust` or Chromium's own subresource-filter component for blocking.
- Phishing and malware protection mechanism (Safe Browsing access for forks is restricted).
- Final licence for WEBCYBER's own code (BSD 3-Clause is provisional).
