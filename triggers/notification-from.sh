#!/usr/bin/env bash
# TRIGGER: an app shows a notification (with some words in it).
#
#   triggers/notification-from.sh com.ubercab --has "arriving" -- actions/say.sh "Your ride is here"
#
#   The app is its package name (Settings → Apps → the app shows it, or File Zone's app info).
#   --has WORDS   only notifications with these words.   --every N, --once as usual.
#   ACTION can use {app} {title} {text}.
# Needs: Termux:API with Notification access (Settings → Notifications → Device & app notifications).
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-notification-list jq

HAS=""
args=()
while [ $# -gt 0 ]; do
  case "$1" in
    --has) HAS="$2"; shift 2 ;;
    *) args+=("$1"); shift ;;
  esac
done
trigger_options "${args[@]}"
APP="${OTHER[0]:-}"
[ -n "$APP" ] || die "Say the app's package name first, like: com.whatsapp"
SEEN="$SNIPS_STATE/notification-from-${APP//[^A-Za-z0-9]/_}.seen"

check() {
  local first=0 id title text
  [ -f "$SEEN" ] || first=1
  touch "$SEEN"
  while IFS=$'\x1f' read -r id title text; do
    [ -n "$id" ] || continue
    grep -qxF "$id" "$SEEN" && continue
    echo "$id" >>"$SEEN"
    [ "$first" = 1 ] && continue
    title="$(printf '%s' "$title" | base64 -d)"
    text="$(printf '%s' "$text" | base64 -d)"
    has_words "$HAS" "$title $text" || continue
    export SNIP_app="$APP" SNIP_title="$title" SNIP_text="$text"
    fire "${ACTION[@]}"
  done < <(termux-notification-list 2>/dev/null | jq -r --arg app "$APP" '.[] | select(.packageName == $app)
      | [((.key // "") + "|" + (.when // "" | tostring)), ((.title // "") | @base64), ((.content // "") | @base64)] | join("\u001f")')
  return 0
}

keep_checking check
