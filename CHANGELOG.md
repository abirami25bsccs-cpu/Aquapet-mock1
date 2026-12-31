# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [06a6406] - 2026-12-31 19:04:59 IST

- **Progression**: `867f759` --> `06a6406`
- **Old Commit Hash**: `867f759`
- **New Commit Hash**: `06a6406`
- **Timestamp (IST)**: `2026-12-31 19:04:59 IST`
- **Commit Message**: `chore: update session keylogger log`

### Progression Summary
Updated the session keylogger log for the latest cleanup and preview work.
No Dart source files changed in this commit.
The greatest folder is now a plain local folder instead of a gitlink.
Release APK and AAB changes remain local and were not committed.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-31__18-02-54.log records the request that the fish compatibility feature is missing.
This commit records that session log only.
No secrets or unrelated files were included.

---

## [36814bb] - 2026-12-31 18:13:32 IST

- **Progression**: `dddaecb` --> `36814bb`
- **Old Commit Hash**: `dddaecb`
- **New Commit Hash**: `36814bb`
- **Timestamp (IST)**: `2026-12-31 18:13:32 IST`
- **Commit Message**: `feat(inhabitants): add fish compatibility checker`

### Progression Summary
Added FishCompatibilityService with a local list of common fish and invertebrates, including water type, temperament, tank size, and incompatible pairs.
Added a Fish compatibility card on tank details that shows Compatible, Warning, Conflict, or Check manually, with reasons and tank mate suggestions.
Added a live compatibility preview in the add/edit inhabitant form so users see conflicts before saving.
Added fish compatibility unit and widget tests; flutter analyze is clean and all 19 tests pass.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-31__18-02-54.log records the request that the fish compatibility feature is missing.
The commit adds the compatibility checker, the tank detail card, the form preview, and tests that match that request.
No secrets or unrelated files were included.

---

## [f969a43] - 2026-12-31 17:40:50 IST

- **Progression**: `46ce97e` --> `8201a1d` --> `f969a43`
- **Old Commit Hash**: `46ce97e` (changelog commit: `8201a1d`)
- **New Commit Hash**: `f969a43`
- **Timestamp (IST)**: `2026-12-31 17:40:50 IST`
- **Commit Message**: `app`

### Progression Summary
Committed updated keylogger logs 2026-12-31__15-00-45.log and 2026-12-31__17-13-59.log with commit message app.
No Source-Code Dart, asset, or config files changed in this commit.
The push also sends the earlier release commit 46ce97e with apk and aab via Git LFS and its changelog commit.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-31__17-13-59.log records the request to push all files and folders to GitHub with commit message app.
The commit adds that new log and the updated 2026-12-31__15-00-45.log, which match the request.
No secrets or unrelated files were included.

---

## [46ce97e] - 2026-12-31 17:20:00 IST

- **Progression**: `eb39bac` --> `1cfd68e` --> `46ce97e`
- **Old Commit Hash**: `eb39bac` (changelog commit: `1cfd68e`)
- **New Commit Hash**: `46ce97e`
- **Timestamp (IST)**: `2026-12-31 17:20:00 IST`
- **Commit Message**: `chore(release): add aquapet 1.0.0 apk and aab via Git LFS`

### Progression Summary
Configured Git LFS tracking for *.apk and *.aab in .gitattributes.
Added release build artifacts apk/aquapet-1.0.0.apk and apk/aquapet-1.0.0.aab via Git LFS.
No Source-Code Dart files were modified.

### Keylogger Report
Latest keylogger log is setup/keylogger/Windows/logs/2026-12-31__17-13-59.log noting that the APK files were not pushed yet.
This commit tracks and pushes both release binaries via Git LFS so they upload reliably to GitHub.
No secrets or unrelated files were included.

---

## [eb39bac] - 2026-12-31 15:46:00 IST

- **Progression**: `95c96a2` --> `a2281d3` --> `eb39bac`
- **Old Commit Hash**: `95c96a2` (changelog commit: `a2281d3`)
- **New Commit Hash**: `eb39bac`
- **Timestamp (IST)**: `2026-12-31 15:46:00 IST`
- **Commit Message**: `docs(assets): add milestone screenshots and keylogger logs`

### Progression Summary
Captured and added all six milestone screenshots (01-app-shell.png through 06-final-dashboard.png) in assets/screenshots/ from the live web preview.
Committed the session keylogger log files under setup/keylogger/Windows/logs/.
Large release binaries (apk/aquapet-1.0.0.apk and apk/aquapet-1.0.0.aab) remain local because GitHub HTTPS push timed out with HTTP 408 on >50 MB blobs.

### Keylogger Report
Latest keylogger log is setup/keylogger/Windows/logs/2026-12-31__15-00-45.log capturing the user requests for all milestones, milestone screenshots, and committing/pushing all files.
Committed files match the requested milestone screenshots and keylogger logs.
No Source-Code Dart files were modified in this commit.

---

## [95c96a2] - 2026-12-31 14:52:55 IST

- **Progression**: `b9671c5` --> `3905c5c` --> `95c96a2`
- **Old Commit Hash**: `b9671c5` (changelog commit: `3905c5c`)
- **New Commit Hash**: `95c96a2`
- **Timestamp (IST)**: `2026-12-31 14:52:55 IST`
- **Commit Message**: `fix(android): apply Kotlin plugin for release build`

### Progression Summary
Applied the org.jetbrains.kotlin.android plugin in android/app/build.gradle.kts so the kotlin compilerOptions block resolves.
Release APK build now succeeds with flutter build apk --release (50.0 MB).
No Dart code changed; analyze and tests remain clean.

### Keylogger Report
Latest keylogger log is setup/keylogger/Windows/logs/2026-12-31__14-06-03.log with the prompt process_the_milestones.
The fix matches the release build requirement of milestone M6.
No log files or secrets were committed.

---

## [b9671c5] - 2026-12-31 14:49:27 IST

- **Progression**: `18f838f` --> `7b4bd53` --> `b9671c5`
- **Old Commit Hash**: `18f838f` (changelog commit: `7b4bd53`)
- **New Commit Hash**: `b9671c5`
- **Timestamp (IST)**: `2026-12-31 14:49:27 IST`
- **Commit Message**: `feat(app): add tank management, maintenance tasks, guide, settings and reminders`

### Progression Summary
Implemented M2 tank management with persistent tank store, add/edit/delete, tank detail, and inhabitant CRUD.
Implemented M4 maintenance tasks with add/edit/delete, overdue badges, completion logging, and recurring due dates.
Implemented M5 offline guide from bundled JSON, settings screen (theme, units, reminders, data reset), and M6 in-app due reminders.
Persisted tanks, readings, tasks, inhabitants, feeding and preferences; flutter analyze clean and all 12 tests pass.

### Keylogger Report
Latest keylogger log is setup/keylogger/Windows/logs/2026-12-31__14-06-03.log with the prompt process_the_milestones.
The committed files cover the remaining milestone plan items requested in that prompt.
No log files or secrets were committed.

---

## [18f838f] - 2026-12-31 14:32:57 IST

- **Progression**: `85a46c4` --> `f966488` --> `18f838f`
- **Old Commit Hash**: `85a46c4` (changelog commit: `f966488`)
- **New Commit Hash**: `18f838f`
- **Timestamp (IST)**: `2026-12-31 14:32:57 IST`
- **Commit Message**: `feat(schedule): add fish feeding schedule with upcoming and completion flow`

### Progression Summary
Added a feeding schedule feature with add feeding time screen, food and amount fields, and date/time picker.
Upcoming feedings list sorted by time, overdue badge, and mark-completed action moving items to completed list.
Wired upcoming feedings into the dashboard schedules card with a one-tap mark fed button.
Verified with flutter analyze (no issues) and flutter test (all 9 tests pass).

### Keylogger Report
Latest keylogger log is setup/keylogger/Windows/logs/2026-12-31__14-06-03.log with the prompt process_the_milestones.
The staged feeding schedule files match the feeding feature requested in the previous session.
No secrets or unrelated files were included; log files were not committed.

---

﻿# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [85a46c4] - 2026-12-31 13:35:04 IST

- **Progression**: `7619c62` --> `62f6cb9` --> `85a46c4`
- **Old Commit Hash**: `7619c62`
- **New Commit Hash**: `85a46c4`
- **Timestamp (IST)**: 2026-12-31 13:35:04 IST
- **Commit Message**: `feat(alerts): add automatic water quality threshold alerts and dashboard highlights`

### Progression Summary
Added WaterQualityAlertService with safe, warning, and dangerous thresholds for pH, ammonia, and temperature.
Alerts are now generated automatically from the latest saved reading and sorted with dangerous alerts first.
Dashboard highlights dangerous or out-of-range reading tiles, shows a danger banner, updates the health summary, and displays an empty state when all readings are safe.
Added unit and widget tests for threshold classification and dashboard danger highlighting; flutter analyze and all 7 tests pass.

### Keylogger Report
Latest Windows keylogger log remains setup/keylogger/Windows/logs/2026-12-31__13-02-26.log (from the previous history-screen prompt); no newer log file was created for this prompt.
Comparison is based on the committed code changes only: threshold alert service, dashboard alert/highlight wiring, and new tests.
No secrets or keylogger log files were included in this commit.

---

## [7619c62] - 2026-12-31 13:23:47 IST

- **Progression**: `a853165` --> `e403c0e` --> `7619c62`
- **Old Commit Hash**: `a853165`
- **New Commit Hash**: `7619c62`
- **Timestamp (IST)**: 2026-12-31 13:23:47 IST
- **Commit Message**: `feat(history): add water quality history screen with charts`

### Progression Summary
Added a Water quality history screen with simple trend charts for pH, ammonia, and temperature using the latest saved readings.
Displayed saved readings with date/time and value chips, plus a helpful empty state before any readings exist.
Wired a History action from the dashboard's Latest reading card so saved readings can be reviewed.
Verified the Source-Code project with flutter analyze (no issues) and flutter test (all passing).

### Keylogger Report
Latest Windows keylogger log: setup/keylogger/Windows/logs/2026-12-31__13-02-26.log; it records the prompt 8 request ("create a water quality history screen...") and the commit-message confirmation ("yes when i need to give the next prommpt").
The requested history screen and charts match the committed changes in parameter_history_screen.dart and dashboard_screen.dart.
No secrets or unrelated log files were included in the commit.

---

## [a853165] - 2026-12-31 13:09:34 IST

- **Progression**: 395cf0a --> 853165
- **Old Commit Hash**: 395cf0a
- **New Commit Hash**: 853165
- **Timestamp (IST)**: 2026-12-31 13:09:34 IST
- **Commit Message**: eat(readings): add pH ammonia temperature water reading entry

### Progression Summary
Added an "Add water reading" screen for pH, ammonia, and temperature with clear units and a date/time picker.
Implemented input validation (required numeric values and safe ranges) before saving readings.
Saved readings to an in-memory store and updated the dashboard to show the latest reading, count, and water-quality status.
Verified the Source-Code project with flutter analyze and flutter test (all passing).

### Keylogger Report
Latest Windows keylogger log file present: setup/keylogger/Windows/logs/2026-12-31__13-02-26.log (newer log files also exist in the same folder); log contents were not read.
Comparison is based on the committed code changes only (water-reading form, validation, dashboard wiring, and storage helper).
No keylogger log contents were accessed or included in this report.

---

## [9c17036] - 2026-12-31 12:28:04 IST

- **Progression**: 2b4a70 --> 9c17036
- **Old Commit Hash**: 2b4a70
- **New Commit Hash**: 9c17036
- **Timestamp (IST)**: 2026-12-31 12:28:04 IST
- **Commit Message**: eat(app): add Aquapet plan and dashboard foundation

### Progression Summary
Saved the approved Aquapet implementation plan and prepared the Flutter project structure inside Source-Code with required lib folders, placeholders, and web/Android Aquapet branding.
Built the Material 3 Aquapet foundation with blue aquarium-inspired light/dark themes, responsive bottom navigation (rail on wide screens), and a dashboard showing tank name/capacity, water quality summary, latest reading, alerts, and upcoming schedules.
Added data model placeholders, utility/service stubs, and bundled JSON assets to support upcoming milestones while keeping the app compiling.
Verified with flutter analyze, flutter test, and flutter build web.

### Keylogger Report
A Windows keylogger log exists at setup/keylogger/Windows/logs/2026-12-31__11-08-14.log (latest non-empty by size; a newer 0-byte 2026-12-31__12-01-22.log also exists). Log contents were not read.
Comparison is based on staged/committed project changes only: implementation plan, Source-Code Flutter foundation/dashboard/web-android updates, and supporting structure files.
No keylogger log contents were accessed or included in this report.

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


