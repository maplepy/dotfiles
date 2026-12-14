#!/usr/bin/env bash
# Flip the focused pane's split: side-by-side <-> stacked, relative to one neighbor.
h=${HERDR_BIN_PATH:-herdr}
p=${HERDR_ACTIVE_PANE_ID:?}
for d in right left down up; do
  n=$($h pane neighbor --direction $d --pane "$p" 2>/dev/null | jq -r '.result.neighbor.neighbor_pane_id // empty')
  [ -n "$n" ] && break
done
[ -n "$n" ] || exit 0
case $d in right|left) split=down ;; *) split=right ;; esac
tab=$($h pane get "$p" | jq -r '.result.pane.tab_id')
$h pane move "$p" --new-tab --no-focus >/dev/null
$h pane move "$p" --tab "$tab" --split $split --target-pane "$n" --focus >/dev/null
