# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [daf51e9] - 2026-12-28 21:41:22 IST

- **Progression**: `092870a` --> `cc38721` --> `daf51e9`
- **Old Commit Hash**: `092870a` (changelog commit: `cc38721`)
- **New Commit Hash**: `daf51e9`
- **Timestamp (IST)**: `2026-12-28 21:41:22 IST`
- **Commit Message**: `feat(profile): add profile dashboard, dark theme switch and docs polish`

### Progression Summary
Added the Profile screen with place/saved counts, optional location controls, dark theme switch, emergency links and local-storage data notes.
Extended widget tests for the profile/theme flow and compact phone layout; documented Chrome preview, web storage fallback and the real screenshot set.
flutter analyze: No issues found; flutter test: 16 passed. Screenshot: assets/screenshots/06-profile-dark.png.

### Keylogger Report
No keylogger log was inspected for this entry.
No comparison with captured keystrokes was performed.

---

## [092870a] - 2026-12-28 21:29:26 IST

- **Progression**: `6196cfa` --> `91689df` --> `092870a`
- **Old Commit Hash**: `6196cfa` (changelog commit: `91689df`)
- **New Commit Hash**: `092870a`
- **Timestamp (IST)**: `2026-12-28 21:29:26 IST`
- **Commit Message**: `feat(location): add optional GPS distances, nearby sorting and map navigation`

### Progression Summary
Added optional location with an in-app privacy explanation before the system prompt, on-device distance badges and Nearest first sorting in Explore.
Place details now offers Navigate with map when coordinates exist; added controller tests for permission/error states and external intents plus widget tests for the location flow.
flutter analyze: No issues found; flutter test: 14 passed. Screenshot: assets/screenshots/05-explore-nearby.png.

### Keylogger Report
No keylogger log was inspected for this entry.
No comparison with captured keystrokes was performed.

---

## [bc3493d] - 2026-12-28 21:04:54 IST

- **Progression**: `138bc37` --> `4a5e244` --> `bc3493d`
- **Old Commit Hash**: `138bc37` (changelog commit: `4a5e244`)
- **New Commit Hash**: `bc3493d`
- **Timestamp (IST)**: `2026-12-28 21:04:54 IST`
- **Commit Message**: `feat(saved): add bookmarked places screen and personal notes`

### Progression Summary
Added the Saved Places tab with live search, bookmark counts, remove/delete actions and empty states.
Place details now supports bookmark toggling and personal notes stored on device, with new widget tests for the bookmark and saved-place flows.
flutter analyze: No issues found; flutter test: 10 passed. Screenshot: assets/screenshots/04-saved-places.png.

### Keylogger Report
No keylogger log was inspected for this entry.
No comparison with captured keystrokes was performed.

---

## [138bc37] - 2026-12-28 20:51:08 IST

- **Progression**: `565db8f` --> `461ecb5` --> `138bc37`
- **Old Commit Hash**: `565db8f` (changelog commit: `461ecb5`)
- **New Commit Hash**: `138bc37`
- **Timestamp (IST)**: `2026-12-28 20:51:08 IST`
- **Commit Message**: `feat(home): add safety dashboard, category shortcuts and emergency access`

### Progression Summary
Built the home dashboard with category shortcuts, recent places and a one-tap emergency access card with confirmation before dialing.
Added the full emergency information screen with Indian helpline numbers and new widget tests for dashboard, category filtering and emergency dialer flow.
flutter analyze: No issues found; flutter test: 9 passed. Screenshot: assets/screenshots/03-home-dashboard.png.

### Keylogger Report
No keylogger log was inspected for this entry.
No comparison with captured keystrokes was performed.

---

## [565db8f] - 2026-12-28 20:41:48 IST

- **Progression**: `8ee272b` --> `3a04697` --> `565db8f`
- **Old Commit Hash**: `8ee272b` (changelog commit: `3a04697`)
- **New Commit Hash**: `565db8f`
- **Timestamp (IST)**: `2026-12-28 20:41:48 IST`
- **Commit Message**: `feat(places): add manual place CRUD, explore search and category filters`

### Progression Summary
Implemented manual place management: validated add/edit form with optional coordinates and notes, place cards, delete confirmation and place details.
Explore tab now supports live search, category filter chips, empty states and place actions, with new widget tests.
flutter analyze: No issues found; flutter test: 7 passed. Screenshot: assets/screenshots/02-explore-places.png.

### Keylogger Report
No keylogger log was inspected for this entry.
No comparison with captured keystrokes was performed.

---

## [8ee272b] - 2026-12-28 20:30:01 IST

- **Progression**: `e59d57b` --> `8ee272b`
- **Old Commit Hash**: `e59d57b`
- **New Commit Hash**: `8ee272b`
- **Timestamp (IST)**: `2026-12-28 20:30:01 IST`
- **Commit Message**: `feat(core): pivot to SafeMate foundation with SQLite, theming and navigation`

### Progression Summary
Replaced CostFlow with SafeMate foundation: models, SQLite repository, controller, services, Material 3 light/dark theme and branded splash/onboarding.
Added four-tab bottom navigation shell, Android rebrand, web platform preview with localStorage repository and M1 tests.
flutter analyze: No issues found; flutter test: 4 passed. Screenshot: assets/screenshots/01-onboarding.png.

### Keylogger Report
No keylogger log was inspected for this entry.
No comparison with captured keystrokes was performed.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
