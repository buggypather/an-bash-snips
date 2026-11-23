#!/usr/bin/env bash
# ACTION: sends a text message (SMS). Because a text can cost money and can't be taken back, it
# only sends with --yes; without it, it asks (when you're there to answer) or just says what it
# would have sent.
#
#   actions/send-text.sh 5551234567 "On my way" --yes
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-sms-send
NUMBER="${1:-}" MESSAGE="${2:-}"
[ -n "$NUMBER" ] && [ -n "$MESSAGE" ] || die "Give the number and the message: actions/send-text.sh 5551234567 \"On my way\" --yes"
if [ "${3:-}" != --yes ]; then
  if [ -t 0 ]; then
    read -r -p "Send \"$MESSAGE\" to $NUMBER? (y/N) " ok
    [[ $ok == [yY]* ]] || { say "Not sent."; exit 0; }
  else
    say "Not sent (add --yes to send without asking): \"$MESSAGE\" to $NUMBER"
    exit 0
  fi
fi
run termux-sms-send -n "$NUMBER" "$MESSAGE"
