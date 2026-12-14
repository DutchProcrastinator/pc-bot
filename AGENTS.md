# AGENTS.md — pc-bot

Telegram notification helper (`tg-notify`) for Linux system events, plus a daily vnstat traffic summary written by `claude -p`. Stack: bash, python3 (stdlib), systemd user units, curl, vnstat. License: GPL-3.0-or-later.

## Cold start
- Read `HANDOFF.md`, `TASKS.md`, `DECISIONS.md` before exploring or editing.

## State sync
- Verify scripts first: `bash -n bin/tg-notify bin/*.sh; python3 -m py_compile bin/app-traffic-* bin/pc-stats bin/pc-stats-root`, then `systemctl --user start vnstat-summary.service`.
- Keep `TASKS.md`, `DECISIONS.md`, `README.md`, `HANDOFF.md` current.
- Keep this file under 60 lines.

## Coding standards
- Bash with `set -euo pipefail`; quote variables; no secrets in the repo.
- Credentials live only in `~/.config/telegram-notify/telegram.env` (chmod 600, gitignored). Never print or commit the token or chat ID.
- Live scripts are symlinks: `~/bin/*` and `~/.config/systemd/user/{vnstat-summary,app-traffic-collect}.*` point into this repo. Edit here, not there.
- After changing a unit file: `systemctl --user daemon-reload`.

## Verification
- `bash -n bin/tg-notify bin/*.sh; python3 -m py_compile bin/app-traffic-*`; `~/bin/tg-notify "test"`; `systemctl --user list-timers vnstat-summary.timer`.

## Git
- Small atomic commits after verified changes; push to `origin main` without asking.

## pc-stats
- `bin/pc-stats` only reports data (no thresholds); homelab-bot decides. Bump `schema` on incompatible changes and update the README reference.
- SMART/RAPL need root: `bin/pc-stats-root` runs as a system timer (`sudo ./install-root-helper.sh`, re-run after edits). Slow checks run hourly via `pc-stats-slow.timer` into `~/.cache/pc-bot/slow.json`.
- Cloud drives (gdrive, proton, OneDrive via GNOME Online Accounts) are only polled by `pc-stats --cloud` every 15 min (`pc-stats-cloud.timer` -> `cloud.json`); never add live cloud calls to the default mode. Never run `rclone about proton:` (or any rclone call on the proton remote): each is a fresh Proton login, which sends login notices and failed-2FA attempts; proton health is read from the existing `~/ProtonDrive` mount instead. SMB shares in `~/mnt` are cheap and stay live.
