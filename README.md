# Caffeinate

A macOS menu bar app that runs `caffeinate -disu` to keep your Mac awake. Opening the app immediately enables sleep prevention. Use the ☕ ON/OFF menu bar item to turn it on or off, or quit the app. Quitting also stops sleep prevention.

## Run

Double-click `run.command` in Finder. It builds the app first if needed. Once built, you can open `dist/Caffeinate.app` directly or add it to the Dock.

## Development and Build

Requires macOS and Xcode Command Line Tools. No additional package dependencies are needed.

```sh
./scripts/build.sh
open dist/Caffeinate.app
```

After changing the source, quit the app and rebuild it. You can also double-click `build.command` to build. The build targets your Mac's current architecture and applies an ad hoc signature for local use. Distribution to other Macs and notarization are not included.

## Project Structure

- `Sources/main.swift`: Menu bar UI and caffeinate process management
- `Resources/Info.plist`: App bundle settings
- `scripts/build.sh`: Compilation, app bundle creation, and signature verification
- `run.command` / `build.command`: Finder shortcuts for launching and building the app
- `dist/`: Generated app
- `.build/`: Regenerable compiler cache
- `docs/사용법.txt`: Quick usage guide in Korean

## Verify Sleep Prevention

```sh
pgrep -fl caffeinate
pmset -g assertions
```

Look for `caffeinate -disu -w <app PID>` and its sleep prevention assertions. Turning sleep prevention off from the menu bar should terminate that caffeinate process. Assertions held by other apps may remain. The `-s` flag applies only while connected to AC power; it does not prevent sleep when the lid is closed.
