#!/usr/bin/env bash
# Transliterate romanized Nepali to Devanagari.
# Usage: nepali-roman.sh huncha -> हुन्छ
# Falls back to the original text if the network/API is unavailable.
set -euo pipefail

text="$*"
[ -z "$text" ] && exit 0

json=$(
  curl -fsS --max-time 8 --get "https://inputtools.google.com/request" \
    --data-urlencode "text=$text" \
    --data "itc=ne-t-i0-und&num=1" 2>/dev/null
) || {
  printf '%s\n' "$text"
  exit 0
}

out=$(
  jq -r 'if .[0] == "SUCCESS" then (.[1][0][1][0] // empty) else empty end' <<<"$json" 2>/dev/null
) || out=""

printf '%s\n' "${out:-$text}"
