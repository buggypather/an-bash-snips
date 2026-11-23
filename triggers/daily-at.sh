#!/usr/bin/env bash
# TRIGGER: every day at a time (24-hour clock), once a day.
#
#   triggers/daily-at.sh 07:30 -- actions/say.sh "Good morning"
#
#   --every N, --once as usual (it checks the clock every N seconds). ACTION can use {time}.
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"

trigger_options "$@"
AT="${OTHER[0]:-}"
[[ $AT =~ ^([01][0-9]|2[0-3]):[0-5][0-9]$ ]] || die "Say the time like 07:30 (24-hour clock)."
STATE="$SNIPS_STATE/daily-at-${AT/:/}"

check() {
  local now today
  now="${SNIPS_NOW:-$(date +%H:%M)}"
  today="${SNIPS_TODAY:-$(date +%F)}"
  # At or after the time, and not done yet today.
  if [[ ! $now < $AT ]] && [ "$(cat "$STATE" 2>/dev/null)" != "$today" ]; then
    echo "$today" >"$STATE"
    export SNIP_time="$now"
    fire "${ACTION[@]}"
  fi
}

keep_checking check
