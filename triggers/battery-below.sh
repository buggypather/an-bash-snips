#!/usr/bin/env bash
# TRIGGER: the battery goes below a level while not charging (once each time it drops).
#
#   triggers/battery-below.sh 20 -- actions/notify.sh "Battery low" "It's at {percent}%"
#
#   --every N  check every N seconds (default 30).   --once  check once and stop.
#   ACTION can use {percent}.
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-battery-status jq

trigger_options "$@"
LEVEL="${OTHER[0]:-}"
[[ $LEVEL =~ ^[0-9]+$ ]] || die "Say the level first, like: triggers/battery-below.sh 20 -- actions/…"
STATE="$SNIPS_STATE/battery-below-$LEVEL"

check() {
  local info percent charging
  info="$(termux-battery-status)"
  percent="$(jq -r '.percentage' <<<"$info")"
  charging="$(jq -r '.status' <<<"$info")"
  if [ "$percent" -lt "$LEVEL" ] && [ "$charging" != "CHARGING" ] && [ "$charging" != "FULL" ]; then
    [ -f "$STATE" ] && return 0
    touch "$STATE"
    export SNIP_percent="$percent"
    fire "${ACTION[@]}"
  else
    rm -f "$STATE"
  fi
}

keep_checking check
