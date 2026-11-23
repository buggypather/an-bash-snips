#!/usr/bin/env bash
# RECIPE: on your home Wi-Fi, the ringer goes quiet and the notifications low.
# Change: "HomeNet" to your Wi-Fi's name (exactly as the phone shows it), and the levels.
cd "$(dirname "$0")/.." || exit 1

triggers/on-wifi.sh "HomeNet" -- \
  actions/all.sh actions/volume.sh ring 1 + actions/volume.sh notification 1 + actions/toast.sh "Home: quiet mode"
