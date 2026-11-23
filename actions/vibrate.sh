#!/usr/bin/env bash
# ACTION: vibrates (for this many milliseconds; default 500).
#
#   actions/vibrate.sh 1000
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-vibrate
run termux-vibrate -d "${1:-500}" -f
