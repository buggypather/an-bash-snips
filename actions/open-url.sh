#!/usr/bin/env bash
# ACTION: opens a web page (or any link: tel:, geo:, mailto:…) in the app for it.
#
#   actions/open-url.sh "https://weather.com"
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
need termux-open-url
[ -n "${1:-}" ] || die "Which address?"
run termux-open-url "$1"
