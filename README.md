# system-notifications-telegram

Small Telegram bot helper for system notifications on Linux, plus a daily vnstat traffic summary written by Claude.

## Contents
- `bin/tg-notify` – send a message: `tg-notify "text"` or `cmd | tg-notify`
- `bin/vnstat-daily-summary.sh` – runs vnstat, has `claude -p` summarize it, saves it to `~/vnstat-summaries/`, sends it to Telegram and as a desktop notification
- `systemd/vnstat-summary.{service,timer}` – user timer, daily at 23:59 (`Persistent=true`, so a missed run happens on next wake/login)

## Setup
1. Create a bot with @BotFather, press Start in a chat with it, send it a message.
2. Get your chat ID from `https://api.telegram.org/bot<TOKEN>/getUpdates`.
3. `mkdir -p ~/.config/telegram-notify && cp telegram.env.example ~/.config/telegram-notify/telegram.env`, fill it in, `chmod 600` it.
4. `ln -s "$PWD"/bin/* ~/bin/ && ln -s "$PWD"/systemd/* ~/.config/systemd/user/` (symlinks keep the repo as the single source)
5. `systemctl --user daemon-reload && systemctl --user enable --now vnstat-summary.timer`

Requires `vnstat` (with vnstatd running), `curl`, and the `claude` CLI. Never commit `telegram.env`.

## Project docs
See `AGENTS.md`, `TASKS.md`, `DECISIONS.md`, `HANDOFF.md`.

## License
GPL-3.0
