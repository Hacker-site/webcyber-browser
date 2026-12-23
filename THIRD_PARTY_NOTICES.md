# Third-party notices

This file lists components WEBCYBER Browser uses or plans to use, with the licence obligations known so far. It is an engineering record, **not legal advice**. It must be re-checked against the exact versions shipped before any public release.

Status key: **Planned** = intended, not yet included in this repository. **Included** = files are in this repository.

| Component | Use | Licence (as understood) | Status | Obligation |
| --- | --- | --- | --- | --- |
| [Chromium](https://www.chromium.org/) | Browser engine and browser layer | Mostly BSD-3-Clause, plus many bundled third-party licences | Planned | Ship Chromium's credits (`about:credits`) page and keep upstream notices |
| EasyList, EasyPrivacy ([licence page](https://easylist.to/pages/licence.html)) | Ad and tracker filter lists | Dual: GPL v3 or later, or CC BY-SA 3.0 or later | Planned | Attribute "The EasyList authors"; keep the licence with the lists; decide how the lists are distributed (separately downloaded data is the simplest) |
| `adblock-rust` | Possible filter-matching engine | MPL 2.0 (to be confirmed against the release used) | Planned, undecided | Keep MPL-covered files under MPL and publish changes to them |
| Cromite patches ([repository](https://github.com/uazo/cromite)) | Reference only | GPL v3 (Bromite-derived patches) and GPL v2+ (Cromite patches) | Not used | Copying any Cromite patch into WEBCYBER would bind the combined work to GPL terms. Nothing is copied |
| Google Safe Browsing API ([terms](https://developers.google.com/safe-browsing/terms)) | Possible phishing and malware protection | Google terms: commercial use prohibited without a separate agreement | Undecided | Needs its own API key; Chromium forks have limited access. Not integrated |

## Names and branding

- "Chromium" is used to describe the engine WEBCYBER is built on.
- WEBCYBER must not use "Chrome", the Chrome logo or Google branding.
- The WEBCYBER logo and name are the project owner's own.

## WEBCYBER's own code

BSD 3-Clause, see [LICENSE](LICENSE). Provisional: the owner may change it before the first release.

## Not included, and why

- **Widevine (protected video playback) and some proprietary media codecs** carry separate licensing. They are not part of this repository, so some streaming sites may not work in a WEBCYBER build.
- **Google sign-in and Chrome Sync** are restricted for third-party Chromium builds, so they are not planned.
