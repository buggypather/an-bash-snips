# shellcheck shell=bash
# Shared by every snippet: messages, a dry-run switch, checking what's installed, filling in
# {placeholders}, and the "keep checking" loop the triggers use. Not run on its own.

SNIPS_STATE="${SNIPS_STATE:-$HOME/.snips}"
mkdir -p "$SNIPS_STATE"

# DRY_RUN=1 in front of any snippet shows what it would do without doing it:
#   DRY_RUN=1 ./recipes/low-battery-warning.sh
DRY_RUN="${DRY_RUN:-0}"

say() { printf '%s\n' "$*" >&2; }
die() { say "$*"; exit 1; }

# Runs a command, or only shows it when DRY_RUN=1.
run() {
  if [ "$DRY_RUN" = 1 ]; then
    say "[dry run] $*"
  else
    "$@"
  fi
}

# Stops with a plain-words hint when something isn't installed.
need() {
  local c
  for c in "$@"; do
    command -v "$c" >/dev/null 2>&1 && continue
    case "$c" in
      termux-*) die "This needs $c: run  pkg install termux-api  in Termux, and install the Termux:API app (from F-Droid, like Termux itself)." ;;
      jq) die "This needs jq: run  pkg install jq  in Termux." ;;
      am) die "This needs am, which comes with Termux (update Termux if it's missing)." ;;
      *) die "This needs $c, which isn't installed." ;;
    esac
  done
}

# Fills {name} in each word with the variable SNIP_name, e.g. {from} with $SNIP_from.
# The filled words are left in the array FILLED.
fill() {
  FILLED=()
  local word name value
  for word in "$@"; do
    while [[ $word =~ \{([a-z_]+)\} ]]; do
      name="${BASH_REMATCH[1]}"
      value="SNIP_$name"
      word="${word//\{$name\}/${!value-}}"
    done
    FILLED+=("$word")
  done
}

# Runs the command a trigger was given (everything after --), with its {placeholders} filled.
fire() {
  fill "$@"
  [ "${#FILLED[@]}" -gt 0 ] || { say "Nothing to run: put the action after --"; return 0; }
  say "▶ ${FILLED[*]}"
  # From the snippets' folder, so actions/… works wherever the trigger was started.
  (cd "$SNIPS_HOME" && "${FILLED[@]}") || say "(that action didn't work: it ended with code $?)"
}

# The triggers' common options: --every SECONDS (how often to check, default 30) and --once (check
# once and stop, for running from a scheduler). What's left (after --) is in the array ACTION.
EVERY=30
ONCE=0
# shellcheck disable=SC2034 # used by the triggers
ACTION=()
OTHER=()
# shellcheck disable=SC2034 # ACTION is used by the triggers
trigger_options() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --every) EVERY="$2"; shift 2 ;;
      --once) ONCE=1; shift ;;
      --) shift; ACTION=("$@"); return 0 ;;
      *) OTHER+=("$1"); shift ;;
    esac
  done
}

# Calls the function named $1 now, then every $EVERY seconds (or only once with --once).
keep_checking() {
  while :; do
    "$1"
    [ "$ONCE" = 1 ] && return 0
    sleep "$EVERY"
  done
}

# Whether `who` matches a sender: part of the name (any case), or the same last 7+ digits of the number.
matches_person() {
  local who="$1" name="$2" number="$3" a b
  [ -z "$who" ] && return 0
  [[ ${name,,} == *"${who,,}"* ]] && return 0
  a="${who//[^0-9]/}"
  b="${number//[^0-9]/}"
  [ "${#a}" -ge 7 ] && [ "${#b}" -ge 7 ] && [ "${a: -7}" = "${b: -7}" ] && return 0
  return 1
}

# Whether `text` has every word of `words` in it (any case). Empty words: always.
has_words() {
  local words="$1" text="${2,,}" w
  for w in $words; do
    [[ $text == *"${w,,}"* ]] || return 1
  done
  return 0
}

# The folder snippets live in (so recipes can call actions wherever the folder is).
SNIPS_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
