#!/usr/bin/env bash
# Connect or disconnect saved machines: enter toggles, esc closes.
set -euo pipefail
herdr=${HERDR_BIN_PATH:-herdr}

while line=$("$herdr" machine list --json |
  jq -r '.[] | "\(.id)\t\(.enabled)\t\(if .enabled then "● on " else "○ off" end)  \(.label)"' |
  fzf --delimiter='\t' --with-nth=3 --reverse --header='enter: connect/disconnect · esc: close'); do
  IFS=$'\t' read -r id enabled _ <<<"$line"
  action=enable
  [[ $enabled == true ]] && action=disable
  "$herdr" machine "$action" "$id" >/dev/null
done
