# HANDOFF.md

## Completed
- 2026-12-14: `bin/pc-stats` (schema 2) writes one JSON snapshot: CPU/RAM/pressure, GPU+extras, disks+I/O, SMART, network, sensors, session, rclone/backup, Claude/git, hourly slow block (updates, journal, firewall, boot). Uploaded every 5 min by `bin/vnstat-upload` to the LXC as `stats.json`.
- New: `bin/pc-stats-root` + `systemd/pc-stats-root.*` + `install-root-helper.sh` (root helper for SMART and CPU power), `systemd/pc-stats-slow.*` (user hourly timer).
- Field reference is in README.md ("stats.json reference"). A plain-text handoff for homelab-bot was given in chat.
- 2026-12-14: `storage.rclone_mounts` now has `kind` and live space for the SMB shares in ~/mnt; new `cloud` block (gdrive, proton, onedrive via GNOME Online Accounts) refreshed by `pc-stats-cloud.timer` every 15 min, not live. Files: `bin/pc-stats`, `systemd/pc-stats-cloud.*`, README, AGENTS.
- Manually refreshed and uploaded `stats.json` to the LXC so homelab-bot can read the new fields.

## Current State
- Clean tree on `main`, pushed. Root helper installed and running; slow and cloud timers enabled.
- `smart.sda` (USB Seagate) reports "SLEEP mode" on purpose (not woken). `sdb` has 136 reallocated sectors (baseline).
- homelab-bot does not read `stats.json` yet (user will instruct it).
- Bot token was pasted in an earlier session; consider `/revoke` in BotFather and update the env file.

## Next Step
- Turn pc-bot into a dashboard with history (stats.json is only a snapshot): decide where samples are stored (local SQLite vs LXC). Files: `bin/pc-stats`, `bin/vnstat-upload`.
