#!/usr/bin/env bash
# ACTION: writes a line (with the date and time) at the end of a log file, to see later what ran.
#
#   actions/log.sh "Text from {from}: {body}"
#
# The file: the second word, or Documents/snips-log.txt on the phone (Termux needs termux-setup-storage
# once to reach it), or ~/snips-log.txt.
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
FILE="${2:-}"
if [ -z "$FILE" ]; then
  if [ -d "$HOME/storage/shared/Documents" ]; then FILE="$HOME/storage/shared/Documents/snips-log.txt"; else FILE="$HOME/snips-log.txt"; fi
fi
if [ "$DRY_RUN" = 1 ]; then say "[dry run] add to $FILE: $1"; else printf "%s  %s\n" "$(date "+%F %H:%M")" "$1" >>"$FILE"; fi
