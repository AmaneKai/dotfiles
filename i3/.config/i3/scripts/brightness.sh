#!/usr/bin/env bash

set -euo pipefail

source "$(dirname "$(readlink -f "$0")")/lib.sh"

readonly BACKLIGHT="intel_backlight"
readonly BACKLIGHT_DIR="/sys/class/backlight/$BACKLIGHT"
readonly STEP_PERCENT=5

clamp() {
  local value=$1 low=$2 high=$3
  (( value < low )) && value=$low
  (( value > high )) && value=$high
  echo "$value"
}

set_backlight() {
  busctl call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
    org.freedesktop.login1.Session SetBrightness ssu backlight "$BACKLIGHT" "$1"
}

main() {
  require busctl
  [[ -r $BACKLIGHT_DIR/brightness ]] || fail "no backlight at $BACKLIGHT_DIR"
  local max current step
  max=$(< "$BACKLIGHT_DIR/max_brightness")
  current=$(< "$BACKLIGHT_DIR/brightness")
  step=$(( max * STEP_PERCENT / 100 ))
  case ${1:-} in
    up)   set_backlight "$(clamp $(( current + step )) "$step" "$max")" ;;
    down) set_backlight "$(clamp $(( current - step )) "$step" "$max")" ;;
    *)    fail "usage: $(basename "$0") up|down" ;;
  esac
}

main "$@"
