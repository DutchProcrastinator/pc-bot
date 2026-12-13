# telegram-notify

Small Telegram bot helper for system notifications on Linux, plus a daily vnstat traffic summary written by Claude.

## Contents
- `bin/tg-notify` – send a message: `tg-notify "text"` or `cmd | tg-notify`
- `bin/vnstat-daily-summary.sh` – runs vnstat, has `claude -p` summarize it, saves it to `~/vnstat-summaries/`, sends it to Telegram and as a desktop notification
- `bin/app-traffic-collect` – long-running collector: parses `nethogs -t` (TCP+UDP, per process) into SQLite at `~/.local/share/telegram-notify/app-traffic.db`; `bin/app-traffic-report [days] [top]` prints top apps
- `systemd/app-traffic-collect.service` – user service (`Restart=always`). Needs `nethogs` with capabilities: `sudo setcap cap_net_admin,cap_net_raw,cap_dac_read_search,cap_sys_ptrace+pe $(which nethogs)`
- `bin/router-traffic-collect` / `bin/router-traffic-report` – polls the TP-Link router (via `tplinkrouterc6u`) every 5 min and logs per-device traffic counters to SQLite; runs on an always-on host as `systemd/router-traffic-collect.service`. Needs `ROUTER_HOST` and `ROUTER_PASSWORD` in `~/.config/telegram-notify/router.env`. Experimental: counter accuracy on the Archer AX55 is unverified, and each poll logs out any open router web UI session
- `systemd/vnstat-summary.{service,timer}` – user timer, daily at 23:59 (`Persistent=true`, so a missed run happens on next wake/login)

## Setup
1. Create a bot with @BotFather, press Start in a chat with it, send it a message.
2. Get your chat ID from `https://api.telegram.org/bot<TOKEN>/getUpdates`.
3. `mkdir -p ~/.config/telegram-notify && cp telegram.env.example ~/.config/telegram-notify/telegram.env`, fill it in, `chmod 600` it.
4. `ln -s "$PWD"/bin/* ~/bin/ && ln -s "$PWD"/systemd/* ~/.config/systemd/user/` (symlinks keep the repo as the single source)
5. `systemctl --user daemon-reload && systemctl --user enable --now vnstat-summary.timer app-traffic-collect.service`

Requires `python3`, `nethogs`, `vnstat` (with vnstatd running), `curl`, and the `claude` CLI. Never commit `telegram.env`.

## Project docs
See `AGENTS.md`, `TASKS.md`, `DECISIONS.md`, `HANDOFF.md`.

## License
GPL-3.0
