#!/usr/bin/env bash
# ACTION: opens your email app with a new email filled in: to, subject and words. Nothing is
# sent: check it, then tap Send, or go Back to keep it as a draft (Gmail and most mail apps do).
#
#   actions/email-draft.sh --to "me@example.com" --subject "Text from {from}" --body "{body}"
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-open-url jq
TO="" SUBJECT="" BODY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --to) TO="$2"; shift 2 ;;
    --subject) SUBJECT="$2"; shift 2 ;;
    --body) BODY="$2"; shift 2 ;;
    *) die "Unknown: $1 (use --to, --subject, --body)" ;;
  esac
done
enc() { jq -rn --arg s "$1" '$s|@uri'; }
run termux-open-url "mailto:$(enc "$TO")?subject=$(enc "$SUBJECT")&body=$(enc "$BODY")"
