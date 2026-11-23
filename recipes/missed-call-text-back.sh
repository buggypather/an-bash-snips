#!/usr/bin/env bash
# RECIPE: after a missed call, a notification with a "Text back" button that sends a reply.
# Nothing is sent unless you tap the button. Change: the reply's words.
cd "$(dirname "$0")/.." || exit 1

triggers/missed-call.sh -- \
  actions/notify.sh "Missed call: {from}" "Tap Text back to send: Sorry I missed you, I will call back soon." \
  --button "Text back" "actions/send-text.sh {number} 'Sorry I missed you, I will call back soon.' --yes"
