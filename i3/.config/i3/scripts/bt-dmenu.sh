#!/usr/bin/env bash

set -euo pipefail

source "$(dirname "$(readlink -f "$0")")/lib.sh"

readonly CONNECT_TIMEOUT_SECONDS=20
readonly AUDIO_SINK_WAIT_ATTEMPTS=20
readonly AUDIO_SINK_WAIT_SECONDS=0.5

is_connected() {
  local info
  info=$(bluetoothctl info "$1")
  [[ $info == *$'\tConnected: yes'* ]]
}

device_label() {
  local mac=$1 name=$2
  if is_connected "$mac"
    then echo "● $name"
    else echo "○ $name"
  fi
}

audio_sink_of() {
  local prefix="bluez_output.${1//:/_}" sinks
  sinks=$(pactl list sinks short)
  awk -v prefix="$prefix" 'index($2, prefix) == 1 { print $2; exit }' <<< "$sinks"
}

use_as_audio_output_once_ready() {
  local mac=$1 sink attempt
  for (( attempt = 0; attempt < AUDIO_SINK_WAIT_ATTEMPTS; attempt++ )); do
    sink=$(audio_sink_of "$mac")
    [[ -n $sink ]] && { use_audio_device sink "$sink"; return 0; }
    sleep "$AUDIO_SINK_WAIT_SECONDS"
  done
}

connect() {
  local mac=$1
  bluetoothctl power on > /dev/null
  if ! timeout "$CONNECT_TIMEOUT_SECONDS" bluetoothctl connect "$mac" > /dev/null; then
    alert "Bluetooth: couldn't connect (is the device on / case open?)"
    return 1
  fi
  use_as_audio_output_once_ready "$mac"
}

toggle_connection() {
  local mac=$1
  if is_connected "$mac"
    then bluetoothctl disconnect "$mac" > /dev/null
    else connect "$mac"
  fi
}

main() {
  require bluetoothctl dmenu pactl i3-nagbar timeout
  local macs=() labels=() mac name index
  while read -r _ mac name; do
    macs+=("$mac")
    labels+=("$(device_label "$mac" "${name:-$mac}")")
  done < <(bluetoothctl devices Paired)
  (( ${#macs[@]} > 0 )) || { alert "No paired bluetooth devices"; exit 1; }
  index=$(choose_index bluetooth "${labels[@]}") || exit 0
  toggle_connection "${macs[index]}"
}

main "$@"
