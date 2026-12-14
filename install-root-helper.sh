#!/usr/bin/env bash
# One-time, run with sudo: installs the root helper + its system timer (SMART and CPU power need root).
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
install -m 755 bin/pc-stats-root /usr/local/bin/pc-stats-root
install -m 644 systemd/pc-stats-root.service systemd/pc-stats-root.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now pc-stats-root.timer
systemctl start pc-stats-root.service
cat /var/lib/pc-bot/root.json | head -c 600; echo
