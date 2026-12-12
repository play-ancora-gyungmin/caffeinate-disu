#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/dist/Caffeinate.app"
mkdir -p "$ROOT/.build/ModuleCache" "$APP/Contents/MacOS"
xcrun swiftc -module-cache-path "$ROOT/.build/ModuleCache" "$ROOT/Sources/main.swift" -o "$APP/Contents/MacOS/Caffeinate" -framework AppKit
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
plutil -lint "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"
codesign --verify --verbose "$APP"
printf '빌드 완료: %s\n' "$APP"
