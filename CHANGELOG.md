# Changelog

## Unreleased

- Retry startup three times at 300 ms intervals. If all four attempts fail, request child termination and quit after the alert is dismissed. The menu still offers retries for unexpected exits and stop failures.

## 0.2.0 (2026-12-19)

- Added an Xcode project, shared scheme and tests. The app requires macOS 14 or later.
- Kept direct execution of `/usr/bin/caffeinate -disu -w <app PID>` and separated session management from the menu bar.
- Show ON only after both idle sleep assertions are active for the child process. Show pending and error states and offer a retry if starting or stopping fails.
- Added English and Korean menu text and tooltips.

## 0.1.0

- Baseline behavior from `f3b0f9c` includes automatic startup, menu bar controls and a child process tied to the app PID.
