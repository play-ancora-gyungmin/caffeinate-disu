#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
xcodebuild -project Caffeinate.xcodeproj -scheme Caffeinate \
    -configuration Release -derivedDataPath "$ROOT/.build/Xcode" \
    -destination 'generic/platform=macOS' ONLY_ACTIVE_ARCH=YES ARCHS="$(uname -m)" build
APP="$ROOT/dist/Caffeinate.app"
mkdir -p "$ROOT/dist"
rsync -a --delete .build/Xcode/Build/Products/Release/Caffeinate.app/ "$APP/"
plutil -lint "$APP/Contents/Info.plist"
codesign --verify --strict "$APP"
printf '빌드 완료: %s\n' "$APP"
