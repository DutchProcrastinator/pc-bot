# DECISIONS.md — Architecture Decision Log

[2026-12-13] systemd user timer, not cloud schedule — vnstat data exists only on the local machine.
[2026-12-13] Timer at 23:59 with `Persistent=true` — summary appears on next wake/login if the machine was off or asleep.
[2026-12-13] Telegram bot for delivery — free, simple `curl` API, reusable for other notifications; WhatsApp has no simple personal API.
[2026-12-13] Credentials in `~/.config/telegram-notify/telegram.env` — kept outside the repo; shared by all scripts via `tg-notify`.
[2026-12-13] Haiku model for summaries — cheap and sufficient for short traffic summaries.
[2026-12-13] Live scripts are symlinks into the repo — single source of truth.
[2026-12-13] Per-app traffic via `nethogs -t` (setcap capabilities, no root) in a user service, stored in SQLite — sees TCP+UDP/QUIC and keeps history. Replaced an earlier `ss -tinp` sampler (TCP only). systemd user IP accounting returns no data. Limits: rates are averaged per 5 s refresh; some traffic stays `(unknown)`.
[2026-12-14] Router per-device traffic collected on an always-on Proxmox container (`/root/router-traffic`, system service) because this PC is not on 24/7. Raw cumulative counters stored; deltas computed in the report so resets are handled later. Experimental until the numbers are checked.

[2026-12-14] Renamed to `pc-bot`; split off a separate always-on `homelab-bot` on the LXC for on-demand and PC-independent stats. Config/data dirs keep the `telegram-notify` name to avoid disrupting the running collector.
[2026-12-14] Router collector and its unit moved to homelab-bot (runs from /opt/homelab-bot on the LXC; env in /etc/homelab-bot/router.env; DB path unchanged).
- [2026-12-14] `pc-stats` emits one versioned JSON file (stats.json) read from /var/lib/homelab-bot/pc/<host>/ by homelab-bot; reads /proc and sysfs directly (no psutil, no root); sent by the existing 5-min `vnstat-upload` instead of a new timer.
- [2026-12-14] pc-stats only collects data; homelab-bot decides what is notable (no thresholds in the collector). SMART and RAPL need root, so a small root-owned helper writes a world-readable JSON instead of setcap on smartctl. Slow/expensive checks (dnf, git, journal) run hourly into a cache that the fast run embeds.
- [2026-12-14] Daily summary replaced by 5-minute `vnstat-upload` to the homelab LXC (digest in homelab-bot).
