# pc-bot

Small Telegram bot helper for system notifications on Linux, plus a daily vnstat traffic summary written by Claude.

## Contents
- `bin/tg-notify` – send a message: `tg-notify "text"` or `cmd | tg-notify`
- `bin/vnstat-daily-summary.sh` – runs vnstat, has `claude -p` summarize it, saves it to `~/vnstat-summaries/`, sends it to Telegram and as a desktop notification
- `bin/app-traffic-collect` – long-running collector: parses `nethogs -t` (TCP+UDP, per process) into SQLite at `~/.local/share/telegram-notify/app-traffic.db`; `bin/app-traffic-report [days] [top]` prints top apps
- `systemd/app-traffic-collect.service` – user service (`Restart=always`). Needs `nethogs` with capabilities: `sudo setcap cap_net_admin,cap_net_raw,cap_dac_read_search,cap_sys_ptrace+pe $(which nethogs)`
- `bin/pc-stats` – prints PC stats as JSON (schema 2, see HANDOFF.md for every field). Stdlib only. `--slow` mode (hourly user timer `pc-stats-slow`) caches updates/git/journal/boot/firewall in `~/.cache/pc-bot/slow.json`. Uploaded as `stats.json` for homelab-bot
- `bin/pc-stats-root` + `systemd/pc-stats-root.{service,timer}` + `install-root-helper.sh` – root system timer (5 min) for SMART and CPU power (RAPL) into `/var/lib/pc-bot/root.json`. Install once with `sudo ./install-root-helper.sh`; re-run after editing the helper
- `systemd/pc-stats-cloud.{service,timer}` – user timer, every 15 min: `pc-stats --cloud` caches Google Drive / Proton / OneDrive quota and health in `~/.cache/pc-bot/cloud.json` (enable with `systemctl --user enable --now pc-stats-cloud.timer`)
- `bin/vnstat-upload` + `systemd/vnstat-upload.{service,timer}` – user timer, every 5 min: uploads vnstat JSON, per-app traffic and `stats.json` to the homelab LXC (`/var/lib/homelab-bot/pc/<host>/`), where homelab-bot puts it in its daily digest (`/vandaag`)
- (disabled, replaced by the upload above) `systemd/vnstat-summary.{service,timer}` – user timer, daily at 23:59 (`Persistent=true`, so a missed run happens on next wake/login)

## Setup
1. Create a bot with @BotFather, press Start in a chat with it, send it a message.
2. Get your chat ID from `https://api.telegram.org/bot<TOKEN>/getUpdates`.
3. `mkdir -p ~/.config/telegram-notify && cp telegram.env.example ~/.config/telegram-notify/telegram.env`, fill it in, `chmod 600` it.
4. `ln -s "$PWD"/bin/* ~/bin/ && ln -s "$PWD"/systemd/* ~/.config/systemd/user/` (symlinks keep the repo as the single source)
5. `systemctl --user daemon-reload && systemctl --user enable --now vnstat-summary.timer app-traffic-collect.service`

Requires `python3`, `smartmontools`, `iw`, `nethogs`, `vnstat` (with vnstatd running), `curl`, and the `claude` CLI. Never commit `telegram.env`.

## stats.json reference (schema 2)
Collector only reports data, no thresholds. Uploaded every 5 min to `/var/lib/homelab-bot/pc/<host>/stats.json`; `ts` is epoch seconds (treat old `ts` as "PC is off"). Sizes are bytes, rates bytes/s, temps C.
- `host, ts, uptime_s`
- `cpu`: `model, threads, percent, freq_mhz_avg, load[1,5,15], temp_c, power_w` (package power, from root helper)
- `memory`: `total, used, available, percent, swap_total, swap_used`
- `pressure`: `cpu|memory|io` -> `some|full` -> `avg10/avg60/avg300` (PSI %; io is often ~25% here because of the busy USB disk, check before alerting)
- `gpus[]`: `vendor, busy_percent, vram_total/used/percent, temp_c, power_w, extra{temp_edge, temp_junction, temp_mem, clock_sclk_mhz, clock_mclk_mhz, fan_rpm, fan_pwm, power_cap_w, voltage_v}` (a single sample; "100% for 4 hours" needs homelab-bot to keep history)
- `disks[]`: `mount, device, fs, total, used, percent` (summary for "free/total")
- `disk_io{dev}`: `read_bps, write_bps, busy_percent`
- `smart{dev}` (root helper, every 5 min, `smart_ts`): NVMe `model, passed, temp_c, power_on_hours, power_cycles, wear_percent_used, available_spare_percent, media_errors, unsafe_shutdowns, critical_warning, data_written_bytes`; SATA `reallocated_sectors, pending_sectors, uncorrectable_sectors, crc_errors`; `{standby:true}` or `{unavailable: msg}` for disks that cannot be read. Note: sdb (WD 5 TB, mypassport) already has 136 reallocated sectors, so alert on change, not on value.
- `network{iface}`: `up, rx_bps, tx_bps, rx_total, tx_total, errors, dropped, speed_mbps, wifi_signal_dbm` (wifi both down now)
- `sensors{chip}`: `fan:<label>` rpm, `temp:<label>` (motherboard, VRM, CPU, RAM `spd5118`, nvme, wifi), `in:<label>` V, `curr:<label>` A (NZXT fan hub, asusec)
- `nvme_temp_c`, `top_rss[]` (top 5 by memory), `failed_units[]`
- `session[]`: `user, type, state, active, locked, idle, idle_for_s` — use for "PC on but user afk" (idle comes from logind IdleHint)
- `storage`: `rclone_mounts[]{mount, remote, kind: smb|cloud, ok, total/used/free (smb only, live statvfs of the LAN shares under ~/mnt: data1, data2, owner1-plex, owner2-plex, intenso, download, all via `data1-smb:`)}` (cloud mounts GoogleDrive/ProtonDrive only get `ok` = is mounted, no network access), `rclone_services{unit: substate}`, `backup{last_finished, age_s, result, exit_status, running, next_run}` (rclone-backup timer, 08/12/16/22h)
- `cloud` (every 15 min via `pc-stats-cloud.timer`, own `ts`; deliberately not live so the providers are not spammed): `gdrive|proton|onedrive` -> `ok, latency_s, total, used, free` (proton only has `ok, latency_s`, checked via the `~/ProtonDrive` mount, since rclone calls on `proton:` trigger Proton login notices) (+ `trashed` for rclone remotes; OneDrive adds `account, attention_needed, files_disabled, state`). OneDrive is the Fedora/GNOME Online Accounts connection (quota via Graph with the local GOA token). `ok:false` for an old `cloud.ts` just means the timer has not run yet.
- `dev`: `claude_processes, claude_last_activity` (epoch of newest session file). Claude token usage is NOT here; it syncs separately via homelab-bot `usage-sync`.
- `slow` (hourly, has its own `ts`): `updates{available, security, kernel_pending, reboot_needed}`, `git{scanned, needs_attention[]{repo, branch, uncommitted_files, unpushed_commits}}` (scans ~/Documents/Projects), `system{journal_errors_1h, journal_errors_24h, journal_top_24h[]{msg,count}, firewall, boot_time, boot_seconds}`
- Any collector failure in `slow` shows as `{"error": ...}` for that block.

## Project docs
See `AGENTS.md`, `TASKS.md`, `DECISIONS.md`, `HANDOFF.md`.

## License
GPL-3.0
