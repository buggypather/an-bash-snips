#!/usr/bin/env bash
# RECIPE: a text with "invoice" in it becomes an email draft to yourself, with the text in it.
# Change: the words after --has, and your email address.
cd "$(dirname "$0")/.." || exit 1

triggers/text-from.sh --has "invoice" -- \
  actions/email-draft.sh --to "you@example.com" --subject "Text from {from}" --body "{from} ({number}) wrote: {body}"
