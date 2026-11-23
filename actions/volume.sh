#!/usr/bin/env bash
# ACTION: sets a volume: ring, notification, music, alarm, call or system, to a level
# (0 is silent; most phones go up to 7 or 15).
#
#   actions/volume.sh ring 0
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-volume
case "${1:-}" in ring|notification|music|alarm|call|system) ;; *) die "Which: ring, notification, music, alarm, call or system?" ;; esac
[[ ${2:-} =~ ^[0-9]+$ ]] || die "To what level (a number, 0 is silent)?"
run termux-volume "$1" "$2"
