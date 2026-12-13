# HANDOFF.md

## Completed
- `bin/tg-notify`, `bin/vnstat-daily-summary.sh`, systemd service and timer (daily 23:59) working and tested.
- Telegram bot `@grawlsystemnotificationsbot` configured; credentials in `~/.config/telegram-notify/telegram.env`.
- Public GitHub repo with README, GPL-3.0 LICENSE and continuity docs.

- Summary is Dutch. Per-app traffic (TCP+UDP) collected by nethogs (`app-traffic-collect` service) and included in the summary.

- Router collector deployed to root@192.168.0.42 (service `router-traffic-collect`, data in `/root/.local/share/router-traffic/router-traffic.db`), started 2026-12-14 00:01.

## Current State
- Clean tree on `main`, pushed to `origin`.
- vnstat was freshly installed, so summaries are empty until data accumulates.
- Bot token was pasted into a chat session; consider revoking via BotFather `/revoke` and updating the env file.

## Next Step
- Fetch the router DB with scp, run `bin/router-traffic-report`, judge accuracy; then (also check per-app numbers look sane) of data, review the Telegram summary quality and tune the prompt (files: `bin/vnstat-daily-summary.sh`, `TASKS.md`).
