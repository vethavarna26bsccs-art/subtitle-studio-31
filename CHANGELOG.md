# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [238634b] - 2026-12-31 12:53:00 IST

- **Progression**: `aef40ff` --> `8d7b734` --> `238634b`
- **Old Commit Hash**: `aef40ff`
- **New Commit Hash**: `238634b`
- **Timestamp (IST)**: `2026-12-31 12:53:00 IST`
- **Commit Message**: `video upload`

### Progression Summary
Captured the latest updates to the session keylogger log file in setup/keylogger/Windows/logs/2026-12-31__12-00-13.log.
Added 19 new log lines recording the continued commit-progression workflow activity.
No application source files were modified in this commit; Subtitle Studio code remains at aef40ff.
Maintained the two-commit progression history chain cleanly.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-31__12-00-13.log is the only file changed in this commit (+19 lines).
It records the developer running git add and invoking /commit-progression-changelog-builder for the video upload milestone.
All changes match the staged log file with no unexpected source modifications.
Previous changelog commit 8d7b734 already documents the full Subtitle Studio and video upload feature build.

---

## [aef40ff] - 2026-12-31 12:44:00 IST

- **Progression**: `8d4777d` --> `aef40ff`
- **Old Commit Hash**: `8d4777d`
- **New Commit Hash**: `aef40ff`
- **Timestamp (IST)**: `2026-12-31 12:44:00 IST`
- **Commit Message**: `video upload`

### Progression Summary
Built the complete Subtitle Studio Flutter app with Welcome, Registration, Login, Home Dashboard, Translate Editor, Review Preview, Profile, and Beginner Guide screens.
Added secure salted password hashing in AuthService and offline subtitle project storage with sample Tamil and Hindi projects in ProjectStore.
Added language selection options for Tamil, Telugu, Malayalam, Hindi, Kannada, and English with preferred subtitle language settings in Profile.
Added the Video Upload feature on the Home Dashboard displaying the uploaded video name, thumbnail preview, and animated upload status.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-31__12-00-13.log is the newest session log and was staged alongside the Subtitle Studio changes.
It corresponds directly to the interactive build session for Subtitle Studio, authentication screens, dashboard navigation, and the video upload feature.
An earlier log, setup/keylogger/Windows/logs/2026-12-31__11-53-00.log, captures the initial workspace setup prior to development.
All staged application files passed flutter analyze and flutter test before committing.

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
