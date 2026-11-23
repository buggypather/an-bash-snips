#!/usr/bin/env bash
# ACTION: does several actions, one after the other, split by a lone +
#
#   actions/all.sh actions/say.sh "Text from {from}" + actions/vibrate.sh 300 + actions/log.sh "{body}"
#
# One that fails doesn't stop the rest.
set -euo pipefail
# shellcheck source=../lib/snips.sh
source "$(dirname "$0")/../lib/snips.sh"
step=()
go() {
  [ "${#step[@]}" -gt 0 ] || return 0
  "${step[@]}" || say "(${step[0]} ended with code $?; going on)"
  step=()
}
cd "$SNIPS_HOME"
for a in "$@"; do
  if [ "$a" = + ]; then go; else step+=("$a"); fi
done
go
