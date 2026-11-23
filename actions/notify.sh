#!/usr/bin/env bash
# ACTION: shows a notification. Optionally with a button that runs a command when tapped.
#
#   actions/notify.sh "Battery low" "It's at 15%"
#   actions/notify.sh "Missed Sam" "Text back?" --button "Text back" "actions/send-text.sh 5551234 'Call you soon' --yes"
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-notification
TITLE="${1:-Snips}" TEXT="${2:-}"
shift $(( $# < 2 ? $# : 2 ))
extra=()
if [ "${1:-}" = --button ]; then
  # The button runs in Termux; the command is run from this folder, so actions/… works.
  extra=(--button1 "$2" --button1-action "cd $(printf %q "$SNIPS_HOME") && $3")
fi
run termux-notification --title "$TITLE" --content "$TEXT" "${extra[@]}"
