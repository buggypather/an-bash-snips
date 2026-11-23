#!/usr/bin/env bash
# ACTION: puts text on the clipboard (to paste anywhere).
#
#   actions/copy.sh "{body}"
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-clipboard-set
printf %s "$*" | run termux-clipboard-set
