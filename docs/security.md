# Security

Status: **policy and plan**. No browser code exists yet, so none of the controls below has been implemented or tested. Every control is listed in [feature-status.md](feature-status.md).

## Principles

1. Keep Chromium's security model intact: sandbox, site isolation, certificate validation. Do not weaken them for features.
2. Ship security updates quickly. An outdated browser is unsafe, and Chromium releases security fixes often.
3. Collect nothing about the user by default. Anything sent to a server needs the user's consent and a visible setting.
4. Never claim a protection exists until it is implemented and a test has passed.

## Secrets handling

| Secret | Where it may live | Where it must never appear |
| --- | --- | --- |
| AI and search API keys | Secret store of the backend service | Browser code, repository, workflow logs |
| Android signing key (keystore) | Offline, backed up, plus an encrypted GitHub secret if CI signs releases | Repository (even private), chat, screenshots |
| GitHub tokens | GitHub secrets | Source files, commit messages |

- `.gitignore` already excludes common secret and keystore file patterns. This is a safety net, not a substitute for care.
- Losing the Android signing key means users cannot receive updates, so it must be backed up.
- If a secret is ever committed, treat it as leaked: revoke and replace it. Deleting the commit is not enough.

## AI privacy

- AI features are off until the user enables them.
- Browsing history is never sent to the AI backend.
- Page content is sent only for an explicit action (for example "summarise this page") after consent.
- The backend does not log question text by default.
- Free tiers of some providers may use submitted data to improve their products (true of the Gemini free tier at the time of Stage 1 research). The AI settings screen must say which provider is active and how it treats data.

## Backend protection

The backend address can be extracted from any app that calls it, so it needs:

- Per-client and global rate limits.
- Request size limits and input validation.
- No open proxy behaviour: only the intended provider calls are possible.
- Clear handling of provider errors and quota exhaustion.

## Browser protections (planned)

- HTTPS-first behaviour and security indicators, using Chromium's own implementation.
- Permission prompts and per-site permission management, using Chromium's own implementation.
- Phishing and malware warnings. **Unresolved**: Google Safe Browsing is free for non-commercial use only, and Chromium forks need their own API key. An alternative mechanism may be required. Public release is blocked until this is settled.
- Safe external-link handling and download warnings.
- Ad and tracker blocking is a privacy feature, not a complete security product, and it will not block everything.

## Android distribution

- Google's Android developer verification began in Indonesia, Singapore and Thailand on 30 September 2026, with wider expansion planned for 2027. Installing a self-built APK may require a free hobbyist account (up to 50 devices) or the advanced sideloading option. Check the current rules before each release.

## Reporting a vulnerability

Until the project has a public security contact, report problems privately to the repository owner. A proper `SECURITY.md` will be added before any public release.
