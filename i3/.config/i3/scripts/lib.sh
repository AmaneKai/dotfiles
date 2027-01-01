fail() {
  printf '%s: %s\n' "$(basename "$0")" "$1" >&2
  exit 1
}

require() {
  local command
  for command in "$@"; do
    command -v "$command" > /dev/null || fail "missing dependency: $command"
  done
}

alert() {
  i3-nagbar -t warning -m "$1" > /dev/null 2>&1 &
}

choose_index() {
  local prompt=$1
  shift
  local labels=("$@") picked index
  picked=$(printf '%s\n' "${labels[@]}" | dmenu -i -l 15 -p "$prompt") || return 1
  for index in "${!labels[@]}"; do
    [[ ${labels[index]} == "$picked" ]] && { echo "$index"; return 0; }
  done
  return 1
}

use_audio_device() {
  local kind=$1 name=$2 streams move stream
  case $kind in
    sink)   streams=sink-inputs    move=move-sink-input ;;
    source) streams=source-outputs move=move-source-output ;;
    *)      fail "unknown audio device kind: $kind" ;;
  esac
  pactl "set-default-$kind" "$name"
  for stream in $(pactl list "$streams" short | cut -f1); do
    pactl "$move" "$stream" "$name" || true
  done
}
