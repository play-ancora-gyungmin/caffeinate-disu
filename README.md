# Caffeinate

A macOS menu bar app that runs `caffeinate -disu` to keep your Mac awake. Opening the app immediately enables sleep prevention. Use the ☕ ON/OFF menu bar item to turn it on or off, or quit the app. Quitting also stops sleep prevention.

The menu bar shows ☕ … while starting or stopping. ON appears after the app confirms both idle sleep assertions for its own child process. If startup cannot be confirmed, the app retries three times at 300 ms intervals. After the fourth failure it requests termination of its child and quits when you dismiss the alert. If an active session ends unexpectedly or stopping fails, use the ☕ ! menu to retry. If stopping times out during quit, the app stays open so you can retry.

## Run

Double-click `run.command` in Finder. It builds the app first if needed. Once built, you can open `dist/Caffeinate.app` directly or add it to the Dock.

## Development and Build

Requires macOS 14 or later to run and Xcode 16 or later to build. Open `Caffeinate.xcodeproj`, select the Caffeinate scheme and My Mac, then use Command-R to run or Command-U to test. Quit any running copy before launching another build.

The Finder and shell scripts use `/Applications/Xcode.app` by default. Set `DEVELOPER_DIR` to another Xcode developer directory if needed. No additional package dependencies are needed.

```sh
./scripts/build.sh
open dist/Caffeinate.app
```

After changing the source, quit the app and rebuild it. You can also double-click `build.command` to build. The build targets your Mac's current architecture and applies an ad hoc signature for local use. Distribution to other Macs and notarization are not included.

## Project Structure

See the [changelog](CHANGELOG.md), [development plan (Korean)](docs/development.md) and [v0.2 results (Korean)](docs/v0.2.md).

- `Caffeinate.xcodeproj`: macOS app, shared scheme and unit test target
- `Tests/`: Bundle and session tests using simulated power requests
- `Sources/`: AppKit entry point, menu bar controller, session state, caffeinate process management and localized strings
- `Resources/Info.plist`: App bundle settings
- `scripts/build.sh`: Compilation, app bundle creation, and signature verification
- `run.command` / `build.command`: Finder shortcuts for launching and building the app
- `dist/`: Generated app
- `.build/`: Xcode build products and caches
- `docs/usage.txt`: Quick usage guide in Korean

## Verify Sleep Prevention

```sh
pgrep -fl caffeinate
pmset -g assertions
```

Look for `caffeinate -disu -w <app PID>` and its sleep prevention assertions. Turning sleep prevention off from the menu bar should terminate that caffeinate process. Assertions held by other apps may remain. The `-s` flag applies only while connected to AC power; it does not prevent sleep when the lid is closed.
