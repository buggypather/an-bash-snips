#!/usr/bin/env bash
# ACTION: says something out loud with the phone's voice.
#
#   actions/say.sh "You have a text from {from}"
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-tts-speak
run termux-tts-speak "$*"
