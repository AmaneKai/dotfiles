#!/bin/bash

set -euo pipefail

readonly SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)"
readonly TARGET="$HOME/.local/bin/aerospace-tabs"

main() {
  mkdir -p "$(dirname "$TARGET")"
  swiftc -O -swift-version 5 "$SOURCE_DIR"/Sources/*.swift -o "$TARGET"
  pkill -x aerospace-tabs || true
  nohup "$TARGET" > /dev/null 2>&1 &
  printf 'built and started %s\n' "$TARGET"
}

main
