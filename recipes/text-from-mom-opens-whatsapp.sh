#!/usr/bin/env bash
# RECIPE: when Mom texts, WhatsApp opens (and the phone says who it is).
# Change: "Mom" to a name in your contacts (or a number), com.whatsapp to any app.
# Run it and leave Termux open (or see the README: running in the background).
cd "$(dirname "$0")/.." || exit 1

triggers/text-from.sh --from "Mom" -- \
  actions/all.sh actions/say.sh "Text from {from}" + actions/open-app.sh com.whatsapp
