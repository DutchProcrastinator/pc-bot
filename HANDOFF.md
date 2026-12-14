# HANDOFF.md

## Completed
- 2026-12-14: `bin/pc-stats` -> `stats.json` (CPU, RAM, GPU/VRAM, disks, temps) uploaded every 5 min with vnstat. homelab-bot does not read it yet.
- 2026-12-14: daily 23:59 Claude summary DISABLED (timer removed, script kept). `vnstat-upload.timer` (5 min) uploads vnstat + app traffic to the LXC; homelab-bot digest shows it.
- `bin/tg-notify`, `bin/vnstat-daily-summary.sh`, systemd service and timer (daily 23:59) working and tested.
- Telegram bot `@grawlsystemnotificationsbot` configured; credentials in `~/.config/telegram-notify/telegram.env`.
- Public GitHub repo with README, GPL-3.0 LICENSE and continuity docs.

- Summary is Dutch. Per-app traffic (TCP+UDP) collected by nethogs (`app-traffic-collect` service) and included in the summary.


## Direction (2026-12-14)
- Project renamed `telegram-notify` -> `pc-bot` (repo, folder, symlinks). Config/data paths still use `telegram-notify` names on purpose.
- Plan: pc-bot = local PC stats (network, disk, failed units, updates, git day, Claude usage, battery...). New repo `homelab-bot` = always-on Telegram listener on the LXC (root@192.168.0.42), on-demand Claude summaries ("geef me een samenvatting van librelinkup-monitor"), scheduled alerts, separate bot, chat-ID allowlist. Router collector should move there.

## Current State
- Clean tree on `main`, pushed to `origin`.
- vnstat was freshly installed, so summaries are empty until data accumulates.
- Bot token was pasted into a chat session; consider revoking via BotFather `/revoke` and updating the env file.

## Next Step (parked: wait for more data)
- Once more data has accumulated, check per-app numbers look sane, review the Telegram summary quality and tune the prompt (files: `bin/vnstat-daily-summary.sh`, `TASKS.md`).
