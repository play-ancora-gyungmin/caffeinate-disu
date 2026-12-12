#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
if [[ ! -x "$ROOT/dist/Caffeinate.app/Contents/MacOS/Caffeinate" ]]; then
    "$ROOT/scripts/build.sh"
fi
open "$ROOT/dist/Caffeinate.app"
