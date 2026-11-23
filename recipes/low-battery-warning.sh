#!/usr/bin/env bash
# RECIPE: under 20% and not charging: a notification, a buzz, and the phone says so.
# Change: 20 to any level.
cd "$(dirname "$0")/.." || exit 1

triggers/battery-below.sh 20 -- \
  actions/all.sh actions/notify.sh "Battery low" "It is at {percent}%. Time to charge." + actions/vibrate.sh 700 + actions/say.sh "Battery at {percent} percent"
