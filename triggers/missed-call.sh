#!/usr/bin/env bash
# TRIGGER: a missed call (from someone, or anyone).
#
#   triggers/missed-call.sh --from "Sam" -- actions/notify.sh "Missed {from}" "Call back?"
#
#   --from WHO as in text-from.sh.   --every N, --once as usual.   ACTION can use {from} {number}.
# Needs: Termux:API with permission to read the call log.
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-call-log jq

FROM=""
args=()
while [ $# -gt 0 ]; do
  case "$1" in
    --from) FROM="$2"; shift 2 ;;
    *) args+=("$1"); shift ;;
  esac
done
trigger_options "${args[@]}"
SEEN="$SNIPS_STATE/missed-call.seen"

check() {
  local first=0 id name number
  [ -f "$SEEN" ] || first=1
  touch "$SEEN"
  while IFS=$'\x1f' read -r id name number; do
    [ -n "$id" ] || continue
    grep -qxF "$id" "$SEEN" && continue
    echo "$id" >>"$SEEN"
    [ "$first" = 1 ] && continue
    matches_person "$FROM" "$name" "$number" || continue
    export SNIP_from="${name:-$number}" SNIP_number="$number"
    fire "${ACTION[@]}"
  done < <(termux-call-log -l 20 2>/dev/null | jq -r '.[] | select((.type // "") | ascii_upcase == "MISSED")
      | [((.phone_number // .number // "") + "|" + (.date // "" | tostring)), (.name // ""), (.phone_number // .number // "")] | join("\u001f")')
  return 0
}

keep_checking check
