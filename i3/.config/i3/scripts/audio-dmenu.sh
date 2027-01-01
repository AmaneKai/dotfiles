#!/usr/bin/env bash

set -euo pipefail

source "$(dirname "$(readlink -f "$0")")/lib.sh"

device_rows() {
  local kind=$1 direction=$2 current
  current=$(pactl "get-default-$kind")
  pactl list "${kind}s" | awk -v kind="$kind" -v direction="$direction" -v current="$current" '
    /^\s*Name: /                                { name = $2 }
    /^\s*Description: / && name !~ /\.monitor$/ {
      sub(/^\s*Description: /, "")
      marker = (name == current) ? "●" : "○"
      printf "%s\t%s\t%s %s  %s\n", kind, name, marker, direction, $0
    }'
}

main() {
  require dmenu pactl
  local rows=() labels=() index kind name
  mapfile -t rows < <(device_rows sink "out"; device_rows source "in ")
  (( ${#rows[@]} > 0 )) || fail "no audio devices"
  mapfile -t labels < <(printf '%s\n' "${rows[@]}" | cut -f3)
  index=$(choose_index audio "${labels[@]}") || exit 0
  IFS=$'\t' read -r kind name _ <<< "${rows[index]}"
  use_audio_device "$kind" "$name"
}

main "$@"
