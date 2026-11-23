#!/usr/bin/env bash
# ACTION: opens an app.
#
#   actions/open-app.sh com.whatsapp
#
# The app is its package name (Settings → Apps → the app; or the Play Store link: ...?id=com.whatsapp).
# On Android 10 and newer, Termux needs "Display over other apps" to open apps while it runs in the
# background (Settings → Apps → Termux → Display over other apps).
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need am
[ -n "${1:-}" ] || die "Which app? Give its package name, like com.whatsapp"
run am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p "$1" >/dev/null
