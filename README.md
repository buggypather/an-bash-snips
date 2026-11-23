# an-bash-snips

Ready-made pieces for automating an Android phone with **Termux**, for people who know a little
bash (or none) and don't want to break anything. Each piece is one small script you can read in a
minute. **Triggers** wait for something to happen (a text from Mom, the battery getting low, getting
home); **actions** do something (open an app, start an email, speak, buzz). Put a trigger and an
action together and you have your own automation:

```bash
triggers/text-from.sh --from "Mom" -- actions/open-app.sh com.whatsapp
```

"When Mom texts, open WhatsApp." Change the words, swap the pieces, chain several actions. The
`recipes/` folder has finished examples to copy.

Prefer tapping blocks to typing? The same ideas for the Automate app are in
[an-automate-snips](https://github.com/buggypather/an-automate-snips).

## Why it's safe to try

- **Nothing here needs root**, changes system settings, or deletes anything. Every script only reads
  (texts, battery, Wi-Fi name, notifications) or does one visible thing (opens an app, shows a
  notification, speaks).
- **Texts are never sent by surprise.** `send-text.sh` only sends with `--yes`; otherwise it asks, or
  just says what it would have sent. Emails are never sent at all: `email-draft.sh` opens your email
  app with the email filled in, and you decide.
- **Try anything first with `DRY_RUN=1`**: it shows what would happen without doing it.

  ```bash
  DRY_RUN=1 ./recipes/low-battery-warning.sh
  ```
- **Stopping is one key**: Ctrl+C in Termux (or close the session). Nothing keeps running unless you
  set it up to (see "Running in the background").
- Each script says at the top what it needs and what it does. Android asks you before Termux:API gets
  any permission (SMS, call log, notifications, location), and you can take it back in Settings.

## Set up (once, about 5 minutes)

1. Install **Termux** and **Termux:API** from [F-Droid](https://f-droid.org/packages/com.termux/)
   (both from the same place; the Play Store versions can't read texts or the call log).
2. In Termux:

   ```bash
   pkg install termux-api jq git
   git clone https://github.com/buggypather/an-bash-snips
   cd an-bash-snips
   ```
3. Try one: `actions/say.sh "Hello"`. The first time a piece needs a permission, Android asks.

## Triggers

| Script | Fires when | Placeholders |
|---|---|---|
| `triggers/text-from.sh [--from WHO] [--has WORDS]` | a new text comes in (from someone, with some words) | `{from}` `{number}` `{body}` |
| `triggers/missed-call.sh [--from WHO]` | you miss a call | `{from}` `{number}` |
| `triggers/notification-from.sh APP [--has WORDS]` | an app shows a notification | `{app}` `{title}` `{text}` |
| `triggers/battery-below.sh LEVEL` | the battery drops under LEVEL% (not charging) | `{percent}` |
| `triggers/on-wifi.sh [NAME]` | the phone joins a Wi-Fi network | `{ssid}` |
| `triggers/daily-at.sh HH:MM` | it's that time (once a day) | `{time}` |

Every trigger also takes `--every SECONDS` (how often it checks; default 30) and `--once` (check once
and stop, for a scheduler). Whatever comes after `--` is the action; `{placeholders}` in it are filled
in, so `actions/say.sh "Text from {from}"` says the person's name.

`WHO` is part of a contact's name (`Mom`, any case) or their number in any form (`555-123-4567`,
`+1 555 123 4567`). Only things that happen **after** a trigger starts count, never old ones.

## Actions

| Script | Does |
|---|---|
| `actions/open-app.sh PACKAGE` | opens an app (`com.whatsapp`, `com.spotify.music`…) |
| `actions/email-draft.sh --to … --subject … --body …` | opens your email app with a new email filled in |
| `actions/notify.sh TITLE TEXT [--button LABEL COMMAND]` | a notification, optionally with a button |
| `actions/send-text.sh NUMBER MESSAGE --yes` | sends a text (only with `--yes`) |
| `actions/say.sh WORDS` | says it out loud |
| `actions/vibrate.sh [MS]` | buzzes |
| `actions/toast.sh WORDS` | a short message on screen |
| `actions/open-url.sh LINK` | opens a web page, map (`geo:`), phone number (`tel:`)… |
| `actions/torch.sh on\|off` | the flashlight |
| `actions/copy.sh WORDS` | puts words on the clipboard |
| `actions/volume.sh STREAM LEVEL` | ringer, notification, music… volume |
| `actions/log.sh WORDS [FILE]` | a dated line in `Documents/snips-log.txt` |
| `actions/all.sh A + B + C` | several actions, one after another |

## Putting pieces together

One trigger, several actions, with `all.sh` and a lone `+` between them:

```bash
triggers/text-from.sh --from "Boss" --has "urgent" -- \
  actions/all.sh actions/say.sh "Urgent text from {from}" + actions/vibrate.sh 1500 + actions/log.sh "{body}"
```

Recipes in `recipes/` (open one, change the lines it says to change, run it):

- `text-from-mom-opens-whatsapp.sh`: Mom texts → the phone says so and WhatsApp opens.
- `text-keyword-to-email-draft.sh`: a text mentioning "invoice" → an email draft to yourself with it.
- `low-battery-warning.sh`: under 20% → notification, buzz, spoken warning.
- `home-wifi-quiet.sh`: home Wi-Fi → ringer and notifications turned down.
- `missed-call-text-back.sh`: missed call → a notification with a **Text back** button.
- `morning-briefing.sh`: 7:30 every morning → "Good morning" and the weather.
- `ride-arriving.sh`: the Uber app says "arriving" → the phone says it out loud.

## Running in the background

A trigger runs as long as Termux does. To keep it going with the screen off:

```bash
termux-wake-lock                       # Termux keeps running (its notification shows it)
nohup ./recipes/low-battery-warning.sh >/dev/null 2>&1 &
```

To start recipes when the phone starts, install **Termux:Boot** (F-Droid), open it once, and put a
small script in `~/.termux/boot/` that runs them. Stop one with `pkill -f low-battery-warning`.

Some notes: Android 10+ needs "Display over other apps" on for Termux to open apps from the
background (`open-app.sh`); the Wi-Fi name needs the Location permission for Termux:API; reading
notifications needs Notification access for Termux:API.

## Make your own

Copy a script, change it, and keep the same shape: read your options, then `trigger_options "$@"`,
a `check` function that calls `fire "${ACTION[@]}"` when it should, and `keep_checking check`.
Everything shared is in `lib/snips.sh` (`run` respects DRY_RUN, `need` explains what to install).
Then add a test in `tests/run.sh`: `bash tests/run.sh` tries every piece on any computer, with
stand-ins for Termux:API in `tests/fake-bin/`.

## License

MIT. Use, change and share them.
