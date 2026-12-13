#!/usr/bin/env bash
# Daily vnstat run + Claude summary
set -euo pipefail
day=$( [ "$(date +%H)" -lt 12 ] && date -d yesterday +%F || date +%F )
out="$HOME/vnstat-summaries/$day.md"
data="$(vnstat -d 7; echo; vnstat -m 3; echo; vnstat -h 2>/dev/null | tail -30; echo; "$HOME/bin/app-traffic-report" 7 5 2>/dev/null || true)"
{
  echo "# vnstat summary $day"
  echo
  printf '%s\n' "$data" | claude -p "Vat deze vnstat-uitvoer samen in het Nederlands in minder dan 120 woorden: verkeer van gisteren/vandaag, vergelijking met het 7-daagse gemiddelde, eventuele opvallende pieken, de maandelijkse trend en welke apps (uit het app-overzicht, alleen TCP, gemeten sinds de start van de meting) het meeste verkeer gebruikten. Platte tekst." --model haiku
} > "$out"
"$HOME/bin/tg-notify" "$(cat "$out")" || true
notify-send "vnstat daily summary" "$(sed -n '3,6p' "$out" | cut -c1-200)" || true
