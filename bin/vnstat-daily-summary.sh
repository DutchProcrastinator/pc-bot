#!/usr/bin/env bash
# Daily vnstat run + Claude summary
set -euo pipefail
day=$( [ "$(date +%H)" -lt 12 ] && date -d yesterday +%F || date +%F )
out="$HOME/vnstat-summaries/$day.md"
data="$(vnstat -d 7; echo; vnstat -m 3; echo; vnstat -h 2>/dev/null | tail -30)"
{
  echo "# vnstat summary $day"
  echo
  printf '%s\n' "$data" | claude -p "Summarize this vnstat output in under 120 words: yesterday's/today's traffic, comparison with the 7-day average, any unusual spikes, and the monthly trend. Plain text." --model haiku
} > "$out"
"$HOME/bin/tg-notify" "$(cat "$out")" || true
notify-send "vnstat daily summary" "$(sed -n '3,6p' "$out" | cut -c1-200)" || true
