# Setup

## 1. Run the disk probe (from an Android phone)

The probe measures a free GitHub runner. It does **not** download Chromium or build anything.

1. Open your repository on github.com in your phone browser. (For the desktop layout, use your browser's "Desktop site" option.)
2. Tap **Actions**.
3. In the left list tap **Disk probe**. If the workflow list is empty, the files from `.github/` were not uploaded correctly; see section 3.
4. Tap **Run workflow**, leave "Also remove preinstalled tools" ticked, tap the green **Run workflow** button.
5. Wait a few minutes, then tap the run and open the **probe** job.
6. The **Summary** page shows two tables, "before" and "after" cleanup. The raw numbers are in the artifact `disk-probe-results`.
7. Copy the numbers into the results table in [known-limitations.md](known-limitations.md), or send a screenshot of the summary page to Claude.

If the first run reports "Actions are disabled", open **Settings > Actions > General** and allow Actions for the repository.

### How to read the result

| Result | Meaning |
| --- | --- |
| All checks PASS after cleanup | Published minimums are met. The next step is a staged source-download test (Stage 3), which still does not prove a full build |
| Disk FAIL | Chromium's published 100 GB requirement is not met on this runner; a free full build here is unlikely. Other options will be proposed with costs and need your approval before anything paid |
| Architecture FAIL | The Android build requires x86-64 |

Costs: public repositories use standard runners at no charge. For a private repository, runs use your account's monthly free minutes. A normal probe run takes a few minutes.

## 1b. Run the Chromium source probe (Stage 3 test)

This measures how much disk and time it takes to download Chromium's Android source without history, install its build dependencies and run its download hooks. It does **not** build Chromium.

1. Go to **Actions > Chromium source probe > Run workflow**.
2. Leave both options as they are and tap the green **Run workflow** button. (Tick "Only download the source" to skip dependencies and hooks.)
3. Expect roughly one to three hours (estimate). The run continues on GitHub even if you close the phone. GitHub stops any job at 6 hours; this one stops itself at 5 hours 40 minutes so the report still appears.
4. When it ends, open the run and its **Summary** page. A table shows each phase's result, time and disk used. Send a screenshot.

The source it downloads is the tip of Chromium's main branch, not a release. A release version is chosen later.

## 1c. Run the Android build test (Stage 3)

This tries to build Chromium for Android (arm64) on the free runner, for up to 5 hours 10 minutes, and then stops cleanly. It does not publish anything.

1. Go to **Actions > Chromium build probe > Run workflow**.
2. Leave the option as it is and tap the green **Run workflow** button.
3. Expect about 5 hours 30 minutes (the run stops itself). The run continues on GitHub even if you close the phone.
4. When it ends, open the run and its **Summary** page. Under "Android build (time-boxed test)" you see how far the build got, the size of the build folder, the smallest free disk and whether an APK was produced. Send a screenshot of the whole Summary.

A build that is stopped by the time limit is a normal result. If an APK was produced, it appears under **Artifacts** as `webcyber-test-apk`. It is a test build signed with a test key, built from the tip of Chromium's main branch. It is not a WEBCYBER release.

## 2. Build machine (later stages)

Chromium cannot be compiled on a phone. These are Chromium's published requirements, not WEBCYBER's:

| Target | Machine |
| --- | --- |
| Android build | x86-64 Linux (Ubuntu recommended), 8 GB RAM minimum (more than 16 GB recommended), 100 GB free disk, Git, Python 3.9+ |
| Linux desktop build | Same as above; build infrastructure uses Ubuntu 22.04 |
| Windows build | Windows 10 or newer, Visual Studio 2026 with "Desktop development with C++", Windows 11 SDK, 100 GB free on an NTFS drive |

Build steps will be added to `build/scripts/` in Stage 3, after the build machine question is settled. They are not written yet.

## 3. Putting these files on GitHub from a phone

**Method A (easiest): connect GitHub to Claude.** In claude.ai, connect your GitHub account and give the Claude GitHub App access to the `webcyber-browser` repository, then ask Claude to push the Stage 2 files. Claude then commits and pushes them and reports the real commit ID.

**Method B: add files by hand on github.com.** Android browsers usually cannot upload whole folders, so create each file with the GitHub editor:

1. Open your repository on github.com and switch the browser to **Desktop site** (easier editing).
2. Tap **Add file > Create new file**.
3. In the name box type the full path, for example `docs/setup.md`. Typing `/` creates folders automatically.
4. Paste the file contents (from the zip you were sent, opened in any text editor) and tap **Commit changes**.
5. Repeat for each file. The essential files are:
   - `.github/workflows/disk-probe.yml`
   - `.github/scripts/disk_probe.sh`
   - `README.md`, `LICENSE`, `THIRD_PARTY_NOTICES.md`, `.gitignore`, `CHROMIUM_VERSION`
   - `docs/architecture.md`, `docs/security.md`, `docs/feature-status.md`, `docs/known-limitations.md`, `docs/setup.md`
6. The empty folders (`backend/`, `patches/`, `src/` and so on) are not needed to run the probe. Each holds only an empty `.gitkeep` file and can be added later.

To run the probe you only need the first two files. Create those first.

After committing, check that **Actions > Disk probe** appears.

## 4. Secrets

Never paste API keys, passwords or signing keys into any file in this repository. See [security.md](security.md).
