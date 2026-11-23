#!/usr/bin/env bash
# ACTION: the flashlight on or off.
#
#   actions/torch.sh on
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-torch
case "${1:-}" in on|off) run termux-torch "$1" ;; *) die "on or off?" ;; esac
