#!/usr/bin/env bash
# TRIGGER: a text message (SMS) comes in, from someone, with some words in it.
#
#   triggers/text-from.sh --from "Mom" --has "call me" -- actions/open-app.sh com.whatsapp
#
#   --from WHO    part of their name as saved in contacts ("Mom"), or their number. Leave out: anyone.
#   --has WORDS   only texts with all these words (any case). Leave out: any text.
#   --every N     check every N seconds (default 30).   --once   check once and stop.
#   -- ACTION     what to do. It can use {from} {number} {body} (the text's words).
#
# Needs: Termux:API with permission to read SMS (from F-Droid; the Play Store version can't),
# and jq. Texts that were already there the first time it runs don't count, only new ones.
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-sms-list jq

FROM=""
HAS=""
args=()
while [ $# -gt 0 ]; do
  case "$1" in
    --from) FROM="$2"; shift 2 ;;
    --has) HAS="$2"; shift 2 ;;
    *) args+=("$1"); shift ;;
  esac
done
trigger_options "${args[@]}"

SEEN="$SNIPS_STATE/text-from.seen"

check() {
  local list first=0 id name number body
  list="$(termux-sms-list -t inbox -l 50 -n 2>/dev/null || echo '[]')"
  [ -f "$SEEN" ] || first=1
  touch "$SEEN"
  # One line per text: an id, the name, the number, and the words (base64, so any text is safe),
  # split by an unusual character (a tab would let empty names slip).
  while IFS=$'\x1f' read -r id name number body; do
    [ -n "$id" ] || continue
    grep -qxF "$id" "$SEEN" && continue
    echo "$id" >>"$SEEN"
    [ "$first" = 1 ] && continue
    body="$(printf '%s' "$body" | base64 -d)"
    matches_person "$FROM" "$name" "$number" || continue
    has_words "$HAS" "$body" || continue
    export SNIP_from="${name:-$number}" SNIP_number="$number" SNIP_body="$body"
    fire "${ACTION[@]}"
  done < <(printf '%s' "$list" | jq -r '.[] | [
      ((._id // .id // "") | tostring) as $i
      | (if $i == "" then ((.number // .address // "") + "|" + (.received // "") + "|" + (.body // "")) else $i end),
      (.sender // .name // ""), (.number // .address // ""), ((.body // "") | @base64)
    ] | join("\u001f")')
  [ "$first" = 1 ] && say "Watching for new texts${FROM:+ from $FROM}${HAS:+ with \"$HAS\"} (the ones already there are skipped)."
  return 0
}

keep_checking check
