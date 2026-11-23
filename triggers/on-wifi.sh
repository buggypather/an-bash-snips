#!/usr/bin/env bash
# TRIGGER: the phone joins a Wi-Fi network (once each time it joins).
#
#   triggers/on-wifi.sh "HomeNet" -- actions/volume.sh ring 2
#
#   Leave out the name: any Wi-Fi.   --every N, --once as usual.   ACTION can use {ssid}.
# Needs: Termux:API with the Location permission (Android only tells apps the Wi-Fi's name then).
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-wifi-connectioninfo jq

trigger_options "$@"
WANT="${OTHER[0]:-}"
STATE="$SNIPS_STATE/on-wifi-${WANT//[^A-Za-z0-9]/_}"

check() {
  local ssid
  ssid="$(termux-wifi-connectioninfo | jq -r '.ssid // ""' | sed 's/^"//; s/"$//')"
  if [ -n "$ssid" ] && [ "$ssid" != "<unknown ssid>" ] && { [ -z "$WANT" ] || [ "$ssid" = "$WANT" ]; }; then
    [ "$(cat "$STATE" 2>/dev/null)" = "$ssid" ] && return 0
    echo "$ssid" >"$STATE"
    export SNIP_ssid="$ssid"
    fire "${ACTION[@]}"
  else
    rm -f "$STATE"
  fi
}

keep_checking check
