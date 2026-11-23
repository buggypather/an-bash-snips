#!/usr/bin/env bash
# RECIPE: when the Uber app says your ride is arriving, the phone says it out loud and buzzes.
# Change: com.ubercab to another app's package name, and the words to look for.
cd "$(dirname "$0")/.." || exit 1

triggers/notification-from.sh com.ubercab --has "arriving" -- \
  actions/all.sh actions/say.sh "Your ride is arriving" + actions/vibrate.sh 1000
