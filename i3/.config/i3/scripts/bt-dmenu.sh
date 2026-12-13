#!/usr/bin/env bash

set -euo pipefail

source "$(dirname "$(readlink -f "$0")")/lib.sh"

readonly CONNECT_TIMEOUT_SECONDS=20
readonly AUDIO_SINK_WAIT_ATTEMPTS=20
readonly AUDIO_SINK_WAIT_SECONDS=0.5
readonly SCAN_SECONDS=10
readonly SCAN_LABEL="+ Scan for new devices"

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
  awk -v prefix="bluez_output.${1//:/_}" 'index($2, prefix) == 1 { print $2; exit }' <<< "$(pactl list sinks short)"
}

use_as_audio_output_once_ready() {
  local mac=$1 sink attempt
  for (( attempt = 0; attempt < AUDIO_SINK_WAIT_ATTEMPTS; attempt++ )); do
    sink=$(audio_sink_of "$mac")
    [[ -n $sink ]] && { use_audio_device sink "$sink"; return 0; }
    sleep "$AUDIO_SINK_WAIT_SECONDS"
  done
}

is_bonded() {
  [[ $(bluetoothctl info "$1") == *$'\tBonded: yes'* ]]
}

scan() {
  bluetoothctl power on > /dev/null
  bluetoothctl pairable on > /dev/null
  notify-send "Bluetooth" "Scanning for ${SCAN_SECONDS}s: put the device in pairing mode"
  timeout "$((SCAN_SECONDS + 2))" bluetoothctl --timeout "$SCAN_SECONDS" scan on > /dev/null 2>&1 || true
}

pair() {
  local mac=$1
  bluetoothctl pairable on > /dev/null
  # A paired-but-not-bonded device must be removed and rediscovered first.
  if [[ $(bluetoothctl info "$mac") == *$'\tPaired: yes'* ]]; then
    bluetoothctl remove "$mac" > /dev/null
    scan
  fi
  if ! timeout "$CONNECT_TIMEOUT_SECONDS" bluetoothctl pair "$mac" > /dev/null; then
    alert "Bluetooth: couldn't pair (is the device in pairing mode?)"
    return 1
  fi
  bluetoothctl trust "$mac" > /dev/null
}

connect() {
  local mac=$1
  bluetoothctl power on > /dev/null
  is_bonded "$mac" || pair "$mac" || return 1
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
  require bluetoothctl dmenu pactl i3-nagbar notify-send timeout
  local macs=() labels=() mac name index
  while read -r _ mac name; do
    macs+=("$mac")
    labels+=("$(device_label "$mac" "${name:-$mac}")")
  done < <(bluetoothctl devices)
  labels+=("$SCAN_LABEL")
  index=$(choose_index bluetooth "${labels[@]}") || exit 0
  if [[ ${labels[index]} == "$SCAN_LABEL" ]]; then
    scan
    exec "$0"
  fi
  toggle_connection "${macs[index]}"
}

main "$@"
