# TASKS.md — Project State & Continuity Tracker

## Current Focus
Daily vnstat summary to Telegram is live; waiting for vnstat to collect real data.

## Immediate Next Steps
1. Once vnstat has a few days of data, check that the summary content is useful and tune the prompt in `bin/vnstat-daily-summary.sh`.
2. Add failure alerting (send a Telegram message if the summary run fails).
3. Reuse `tg-notify` for other system events (e.g. failed systemd units, disk space).

4. Review router per-device data (container 192.168.0.42, `scp` the db, run `bin/router-traffic-report <db>`); decide whether to add it to the daily summary.

## Active Bugs / Blockers
- None.

## Recently Completed
- [2026-12-13] Per-app traffic collector (`app-traffic-collect` via nethogs, `app-traffic-report`) added to the summary.
- [2026-12-13] Summary prompt switched to Dutch.
- [2026-12-13] Built `tg-notify`, vnstat summary script and daily 23:59 systemd timer; moved live scripts to symlinks into this repo.
