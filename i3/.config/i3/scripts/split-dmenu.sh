#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(dirname "$(readlink -f "$0")")
readonly SCRIPT_DIR

source "$SCRIPT_DIR/lib.sh"

readonly SPLIT_MARK=_i3_split
readonly UNSPLIT_MARK=_i3_unsplit

prompt_for() {
  case ${1:-} in
    h) echo "split |" ;;
    v) echo "split -" ;;
    *) fail "usage: $(basename "$0") <h|v>" ;;
  esac
}

workspace_snapshot() {
  i3-msg -t get_tree | python3 "$SCRIPT_DIR/split-tree.py"
}

split_prefix() {
  local split_id=$1 in_split=$2
  [[ -n $split_id ]] || return 0
  if [[ $in_split == 1 ]]
    then printf '● '
    else printf '○ '
  fi
}

window_label() {
  local split_id=$1 number=$2 in_split=$3 app=$4 title=$5
  local prefix detail=$title
  prefix=$(split_prefix "$split_id" "$in_split")
  if [[ -n $app && -n $title ]]; then
    detail="$app  $title"
  elif [[ -n $app ]]; then
    detail=$app
  fi
  printf '%s%d  %s\n' "$prefix" "$number" "$detail"
}

split_with_partner() {
  local anchor_id=$1 partner_id=$2 orientation=$3
  [[ -n $anchor_id && -n $partner_id ]] || return 0
  i3-msg -q \
    "[con_id=\"$anchor_id\"] mark --add $SPLIT_MARK;" \
    "[con_id=\"$anchor_id\"] split $orientation;" \
    "[con_id=\"$partner_id\"] move window to mark $SPLIT_MARK;" \
    "[con_id=\"$anchor_id\"] unmark $SPLIT_MARK;" \
    "[con_id=\"$anchor_id\"] focus"
}

unsplit_container() {
  local anchor_id=$1 tabbed_id=$2 members_csv=$3 member_id
  [[ -n $anchor_id ]] || return 0
  if [[ -z $tabbed_id ]]; then
    i3-msg -q "[con_id=\"$anchor_id\"] layout tabbed; [con_id=\"$anchor_id\"] focus"
    return
  fi
  [[ -n $members_csv ]] || return 0
  i3-msg -q "[con_id=\"$tabbed_id\"] mark --add $UNSPLIT_MARK"
  IFS=',' read -ra members <<< "$members_csv"
  for member_id in "${members[@]}"; do
    i3-msg -q "[con_id=\"$member_id\"] move window to mark $UNSPLIT_MARK"
  done
  i3-msg -q "unmark $UNSPLIT_MARK" || true
  i3-msg -q "[con_id=\"$anchor_id\"] focus"
}

dispatch_choice() {
  local choice=$1 anchor_id=$2 tabbed_id=$3 members_csv=$4 orientation=$5
  case $choice in
    unsplit) unsplit_container "$anchor_id" "$tabbed_id" "$members_csv" ;;
    next)    i3-msg -q "split $orientation" ;;
    split:*) split_with_partner "$anchor_id" "${choice#split:}" "$orientation" ;;
  esac
}

main() {
  require dmenu i3-msg python3
  (( $# == 1 )) || fail "usage: $(basename "$0") <h|v>"
  local orientation=$1 prompt
  prompt=$(prompt_for "$orientation")
  local anchor_id="" split_id="" tabbed_id="" members_csv=""
  local actions=() labels=() count=0 kind col1 col2 col3 col4
  while IFS=$'\x1f' read -r kind col1 col2 col3 col4; do
    if [[ $kind == ANCHOR ]]; then
      anchor_id=$col1
      split_id=$col2
      tabbed_id=$col3
      members_csv=$col4
      [[ -n $split_id ]] && { actions+=("unsplit"); labels+=("×  unsplit"); }
    elif [[ $kind == WINDOW ]]; then
      count=$((count + 1))
      actions+=("split:$col1")
      labels+=("$(window_label "$split_id" "$count" "$col2" "$col3" "$col4")")
    fi
  done < <(workspace_snapshot)
  [[ -n $anchor_id ]] || exit 0
  if (( count == 0 )); then
    i3-msg -q "split $orientation"
    exit 0
  fi
  actions+=("next")
  labels+=("+  next window")
  local index
  index=$(choose_index "$prompt" "${labels[@]}") || exit 0
  dispatch_choice "${actions[index]}" "$anchor_id" "$tabbed_id" "$members_csv" "$orientation"
}

main "$@"
