# HANDOFF.md

## Completed
- `bin/tg-notify`, `bin/vnstat-daily-summary.sh`, systemd service and timer (daily 23:59) working and tested.
- Telegram bot `@grawlsystemnotificationsbot` configured; credentials in `~/.config/telegram-notify/telegram.env`.
- Public GitHub repo with README, GPL-3.0 LICENSE and continuity docs.

- Summary is Dutch. Per-app traffic (TCP+UDP) collected by nethogs (`app-traffic-collect` service) and included in the summary.

## Current State
- Clean tree on `main`, pushed to `origin`.
- vnstat was freshly installed, so summaries are empty until data accumulates.
- Bot token was pasted into a chat session; consider revoking via BotFather `/revoke` and updating the env file.

## Next Step
- After a few days (also check per-app numbers look sane) of data, review the Telegram summary quality and tune the prompt (files: `bin/vnstat-daily-summary.sh`, `TASKS.md`).
