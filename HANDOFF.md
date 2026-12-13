# HANDOFF.md

## Completed
- `bin/tg-notify`, `bin/vnstat-daily-summary.sh`, systemd service and timer (daily 23:59) working and tested.
- Telegram bot `@grawlsystemnotificationsbot` configured; credentials in `~/.config/telegram-notify/telegram.env`.
- Public GitHub repo with README, GPL-3.0 LICENSE and continuity docs.

- Summary is Dutch. Per-app traffic (TCP+UDP) collected by nethogs (`app-traffic-collect` service) and included in the summary.

- Router collector deployed to root@192.168.0.42 (service `router-traffic-collect`, data in `/root/.local/share/router-traffic/router-traffic.db`), started 2026-12-14 00:01.

## Direction (2026-12-14)
- Project renamed `telegram-notify` -> `pc-bot` (repo, folder, symlinks). Config/data paths still use `telegram-notify` names on purpose.
- Plan: pc-bot = local PC stats (network, disk, failed units, updates, git day, Claude usage, battery...). New repo `homelab-bot` = always-on Telegram listener on the LXC (root@192.168.0.42), on-demand Claude summaries ("geef me een samenvatting van librelinkup-monitor"), scheduled alerts, separate bot, chat-ID allowlist. Router collector should move there.

## Current State
- Clean tree on `main`, pushed to `origin`.
- vnstat was freshly installed, so summaries are empty until data accumulates.
- Bot token was pasted into a chat session; consider revoking via BotFather `/revoke` and updating the env file.

## Next Step (parked: wait for more data)
- Fetch the router DB with scp, run `bin/router-traffic-report`, judge accuracy; then (also check per-app numbers look sane) of data, review the Telegram summary quality and tune the prompt (files: `bin/vnstat-daily-summary.sh`, `TASKS.md`).
