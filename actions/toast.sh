#!/usr/bin/env bash
# ACTION: a short message at the bottom of the screen.
#
#   actions/toast.sh "Done"
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-toast
run termux-toast "$*"
