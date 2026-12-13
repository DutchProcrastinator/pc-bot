# DECISIONS.md — Architecture Decision Log

[2026-12-13] systemd user timer, not cloud schedule — vnstat data exists only on the local machine.
[2026-12-13] Timer at 23:59 with `Persistent=true` — summary appears on next wake/login if the machine was off or asleep.
[2026-12-13] Telegram bot for delivery — free, simple `curl` API, reusable for other notifications; WhatsApp has no simple personal API.
[2026-12-13] Credentials in `~/.config/telegram-notify/telegram.env` — kept outside the repo; shared by all scripts via `tg-notify`.
[2026-12-13] Haiku model for summaries — cheap and sufficient for short traffic summaries.
[2026-12-13] Live scripts are symlinks into the repo — single source of truth.
[2026-12-13] Per-app traffic via `ss -tinp` sampled every minute into SQLite (`~/.local/share/telegram-notify/app-traffic.db`) — needs no root and keeps history. systemd user IP accounting returns no data, nethogs/bandwhich need root or capabilities. Limits: TCP only (no UDP/QUIC), own processes only, short-lived sockets between samples are missed.
