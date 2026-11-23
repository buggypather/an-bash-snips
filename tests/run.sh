#!/usr/bin/env bash
# Tries every trigger and action with stand-ins for Termux:API (tests/fake-bin), on any computer
# with bash and jq:  bash tests/run.sh
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
ROOT="$PWD"
export PATH="$ROOT/tests/fake-bin:$PATH"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
export FIXTURES="$WORK/fix" CALLS="$WORK/calls" SNIPS_STATE="$WORK/state" HOME="$WORK/home"
mkdir -p "$FIXTURES" "$HOME"
pass=0 fail=0

fresh() { rm -rf "$SNIPS_STATE"; : >"$CALLS"; }
check() { # name, expected, actual
  if [ "$2" = "$3" ]; then pass=$((pass + 1)); else fail=$((fail + 1)); printf 'FAIL %s\n  wanted: %s\n  got:    %s\n' "$1" "$2" "$3"; fi
}
calls() { cat "$CALLS"; }

# ---- text-from ----
fresh
cat >"$FIXTURES/sms.json" <<'J'
[{"_id": 1, "sender": "Mom", "number": "+1 (555) 123-4567", "received": "2026-11-22 08:00", "body": "old one"}]
J
bash triggers/text-from.sh --from Mom --once -- actions/say.sh "{from}: {body}" 2>/dev/null
check "text-from: texts already there are skipped" "" "$(calls)"
cat >"$FIXTURES/sms.json" <<'J'
[{"_id": 3, "sender": "Sam", "number": "5559990000", "body": "call me"},
 {"_id": 2, "sender": "Mom", "number": "+1 (555) 123-4567", "body": "Please CALL me, love"},
 {"_id": 1, "sender": "Mom", "number": "+1 (555) 123-4567", "body": "old one"}]
J
bash triggers/text-from.sh --from mom --has "call me" --once -- actions/say.sh "{from}: {body}" 2>/dev/null
check "text-from: a new text from Mom with the words" "termux-tts-speak [Mom: Please CALL me, love]" "$(calls)"
: >"$CALLS"
bash triggers/text-from.sh --from mom --once -- actions/say.sh "{body}" 2>/dev/null
check "text-from: each text only once" "" "$(calls)"
fresh
echo '[]' >"$FIXTURES/sms.json"
bash triggers/text-from.sh --from 5551234567 --once -- actions/toast.sh "{number}" 2>/dev/null
echo '[{"_id": 9, "number": "+1 555-123-4567", "body": "hi"}]' >"$FIXTURES/sms.json"
bash triggers/text-from.sh --from 5551234567 --once -- actions/toast.sh "{from} {number}" 2>/dev/null
check "text-from: by number, any way it's written" "termux-toast [+1 555-123-4567 +1 555-123-4567]" "$(calls)"

# ---- battery-below ----
fresh
echo '{"percentage": 15, "status": "DISCHARGING"}' >"$FIXTURES/battery.json"
bash triggers/battery-below.sh 20 --once -- actions/notify.sh "Low" "{percent}%" 2>/dev/null
bash triggers/battery-below.sh 20 --once -- actions/notify.sh "Low" "{percent}%" 2>/dev/null
check "battery-below: once while it stays low" "termux-notification [--title] [Low] [--content] [15%]" "$(calls)"
echo '{"percentage": 15, "status": "CHARGING"}' >"$FIXTURES/battery.json"
bash triggers/battery-below.sh 20 --once -- actions/toast.sh x 2>/dev/null
echo '{"percentage": 14, "status": "DISCHARGING"}' >"$FIXTURES/battery.json"
: >"$CALLS"
bash triggers/battery-below.sh 20 --once -- actions/toast.sh "{percent}" 2>/dev/null
check "battery-below: again after charging" "termux-toast [14]" "$(calls)"

# ---- on-wifi ----
fresh
echo '{"ssid": "\"HomeNet\""}' >"$FIXTURES/wifi.json"
bash triggers/on-wifi.sh HomeNet --once -- actions/volume.sh ring 1 2>/dev/null
bash triggers/on-wifi.sh HomeNet --once -- actions/volume.sh ring 1 2>/dev/null
check "on-wifi: once on joining" "termux-volume [ring] [1]" "$(calls)"
echo '{"ssid": "Cafe"}' >"$FIXTURES/wifi.json"
bash triggers/on-wifi.sh HomeNet --once -- actions/volume.sh ring 1 2>/dev/null
check "on-wifi: not another network" "termux-volume [ring] [1]" "$(calls)"

# ---- daily-at ----
fresh
SNIPS_NOW=07:00 SNIPS_TODAY=2026-11-22 bash triggers/daily-at.sh 07:30 --once -- actions/say.sh "Morning" 2>/dev/null
check "daily-at: not before the time" "" "$(calls)"
SNIPS_NOW=07:31 SNIPS_TODAY=2026-11-22 bash triggers/daily-at.sh 07:30 --once -- actions/say.sh "Morning {time}" 2>/dev/null
SNIPS_NOW=09:00 SNIPS_TODAY=2026-11-22 bash triggers/daily-at.sh 07:30 --once -- actions/say.sh "Morning {time}" 2>/dev/null
check "daily-at: once that day" "termux-tts-speak [Morning 07:31]" "$(calls)"
: >"$CALLS"
SNIPS_NOW=07:30 SNIPS_TODAY=2026-11-23 bash triggers/daily-at.sh 07:30 --once -- actions/say.sh "Next" 2>/dev/null
check "daily-at: the next day" "termux-tts-speak [Next]" "$(calls)"

# ---- missed-call ----
fresh
echo '[]' >"$FIXTURES/calls.json"
bash triggers/missed-call.sh --once -- actions/toast.sh x 2>/dev/null
echo '[{"name": "Sam", "phone_number": "5559990000", "type": "MISSED", "date": "2026-11-22 10:00"}, {"name": "Al", "phone_number": "1", "type": "INCOMING", "date": "x"}]' >"$FIXTURES/calls.json"
bash triggers/missed-call.sh --once -- actions/toast.sh "{from} {number}" 2>/dev/null
check "missed-call: missed calls only" "termux-toast [Sam 5559990000]" "$(calls)"

# ---- notification-from ----
fresh
echo '[]' >"$FIXTURES/notifications.json"
bash triggers/notification-from.sh com.ubercab --once -- actions/toast.sh x 2>/dev/null
echo '[{"packageName": "com.ubercab", "key": "a", "when": 5, "title": "Uber", "content": "Your driver is arriving now"}, {"packageName": "com.ubercab", "key": "b", "when": 6, "title": "Uber", "content": "Rate your trip"}, {"packageName": "x", "key": "c", "title": "arriving", "content": "arriving"}]' >"$FIXTURES/notifications.json"
bash triggers/notification-from.sh com.ubercab --has arriving --once -- actions/say.sh "{app}: {text}" 2>/dev/null
check "notification-from: that app, with the words" "termux-tts-speak [com.ubercab: Your driver is arriving now]" "$(calls)"

# ---- actions ----
fresh
bash actions/email-draft.sh --to "me@x.com" --subject "Hi & bye" --body "Line 1
Line 2" 2>/dev/null
check "email-draft: everything in the link, encoded" "termux-open-url [mailto:me%40x.com?subject=Hi%20%26%20bye&body=Line%201%0ALine%202]" "$(calls)"
fresh
bash actions/send-text.sh 555 "hi" </dev/null 2>/dev/null
check "send-text: nothing sent without --yes" "" "$(calls)"
bash actions/send-text.sh 555 "hi" --yes 2>/dev/null
check "send-text: sent with --yes" "termux-sms-send [-n] [555] [hi]" "$(calls)"
fresh
bash actions/open-app.sh com.whatsapp 2>/dev/null
check "open-app" "am [start] [-a] [android.intent.action.MAIN] [-c] [android.intent.category.LAUNCHER] [-p] [com.whatsapp]" "$(calls)"
fresh
bash actions/all.sh actions/say.sh one + actions/nope.sh + actions/vibrate.sh 300 2>/dev/null
check "all: each in turn, past one that fails" "termux-tts-speak [one]
termux-vibrate [-d] [300] [-f]" "$(calls)"
fresh
bash actions/copy.sh "a b" 2>/dev/null
check "copy" "termux-clipboard-set [a b]" "$(calls)"
fresh
DRY_RUN=1 bash actions/torch.sh on 2>/dev/null
check "DRY_RUN=1 does nothing" "" "$(calls)"
bash actions/log.sh "hello" "$WORK/log.txt" 2>/dev/null
check "log" "1" "$(grep -c '  hello$' "$WORK/log.txt")"
fresh
bash actions/notify.sh "T" "x" --button "Go" "actions/toast.sh hi" 2>/dev/null
check "notify: a button runs from the snippets folder" "termux-notification [--title] [T] [--content] [x] [--button1] [Go] [--button1-action] [cd $(printf %q "$ROOT") && actions/toast.sh hi]" "$(calls)"

# ---- a recipe, start to finish (a copy that checks once instead of all the time) ----
fresh
T="$ROOT/recipes/.test-recipe.sh"
sed 's/-- \\$/--once -- \\/' recipes/text-keyword-to-email-draft.sh >"$T"
echo '[]' >"$FIXTURES/sms.json"
timeout 10 bash "$T" 2>/dev/null
echo '[{"_id": 5, "sender": "Shop", "number": "123", "body": "Your invoice is ready"}]' >"$FIXTURES/sms.json"
timeout 10 bash "$T" 2>/dev/null
rm -f "$T"
check "recipe: text with invoice → email draft" "termux-open-url [mailto:you%40example.com?subject=Text%20from%20Shop&body=Shop%20%28123%29%20wrote%3A%20Your%20invoice%20is%20ready]" "$(calls)"

echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
