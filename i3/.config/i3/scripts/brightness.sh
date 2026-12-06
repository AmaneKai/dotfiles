#!/usr/bin/env bash

set -euo pipefail

source "$(dirname "$(readlink -f "$0")")/lib.sh"

readonly BACKLIGHT_ROOT="/sys/class/backlight"
readonly STEP_PERCENT=5

find_backlight() {
  local entry
  for entry in "$BACKLIGHT_ROOT"/*; do
    [[ -r $entry/brightness ]] && { basename "$entry"; return 0; }
  done
  return 1
}

clamp() {
  local value=$1 low=$2 high=$3
  (( value < low )) && value=$low
  (( value > high )) && value=$high
  echo "$value"
}

set_backlight() {
  busctl call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
    org.freedesktop.login1.Session SetBrightness ssu backlight "$1" "$2"
}

main() {
  require busctl
  local backlight max current step
  backlight=$(find_backlight) || fail "no backlight in $BACKLIGHT_ROOT"
  max=$(< "$BACKLIGHT_ROOT/$backlight/max_brightness")
  current=$(< "$BACKLIGHT_ROOT/$backlight/brightness")
  step=$(( max * STEP_PERCENT / 100 ))
  case ${1:-} in
    up)   set_backlight "$backlight" "$(clamp $(( current + step )) "$step" "$max")" ;;
    down) set_backlight "$backlight" "$(clamp $(( current - step )) "$step" "$max")" ;;
    *)    fail "usage: $(basename "$0") up|down" ;;
  esac
}

main "$@"
