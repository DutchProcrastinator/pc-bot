# HANDOFF.md

## Completed
- 2026-12-14: `bin/pc-stats` -> `stats.json` (schema 2) uploaded every 5 min with vnstat. homelab-bot does not read it yet. See "stats.json contents" below.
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

## stats.json contents (schema 2) — for homelab-bot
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
- `storage`: `rclone_mounts[]{mount, remote, ok}`, `rclone_services{unit: substate}`, `backup{last_finished, age_s, result, exit_status, running, next_run}` (rclone-backup timer, 08/12/16/22h)
- `dev`: `claude_processes, claude_last_activity` (epoch of newest session file). Claude token usage is NOT here; it syncs separately via homelab-bot `usage-sync`.
- `slow` (hourly, has its own `ts`): `updates{available, security, kernel_pending, reboot_needed}`, `git{scanned, needs_attention[]{repo, branch, uncommitted_files, unpushed_commits}}` (scans ~/Documents/Projects), `system{journal_errors_1h, journal_errors_24h, journal_top_24h[]{msg,count}, firewall, boot_time, boot_seconds}`
- Any collector failure in `slow` shows as `{"error": ...}` for that block.

## Install notes
- `sudo ./install-root-helper.sh` once (and after editing `bin/pc-stats-root`). Slow timer: `systemctl --user enable --now pc-stats-slow.timer` (symlinked units).

## Open / next
- `sda` (USB Seagate Expansion) returns no SMART data; helper was updated to say why but the re-install (`sudo ./install-root-helper.sh`) was not yet confirmed. Check `/var/lib/pc-bot/root.json` -> `smart.sda`.
- Later: turn pc-bot into a dashboard with history (needs stored samples; stats.json is a snapshot only).
- A busy-but-working disk (100% busy, high I/O pressure) is not a problem by itself; homelab-bot should not alert on that alone.
