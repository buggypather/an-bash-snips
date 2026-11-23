#!/usr/bin/env bash
# RECIPE: at 7:30 every morning, a greeting, the battery and the weather page.
# Change: the time, and the weather address for your town.
cd "$(dirname "$0")/.." || exit 1

triggers/daily-at.sh 07:30 -- \
  actions/all.sh actions/say.sh "Good morning" + actions/open-url.sh "https://wttr.in/?format=3"
