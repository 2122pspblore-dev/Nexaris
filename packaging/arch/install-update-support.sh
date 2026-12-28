#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
install -Dm755 "$ROOT/nexaris-update" /usr/bin/nexaris-update
install -Dm644 "$ROOT/nexaris-update-check.service" /usr/lib/systemd/system/nexaris-update-check.service
install -Dm644 "$ROOT/nexaris-update-check.timer" /usr/lib/systemd/system/nexaris-update-check.timer

echo "Nexaris update support installed."
echo "Run 'nexaris-update check' to check for updates."
echo "Enable scheduled checks with: sudo systemctl enable --now nexaris-update-check.timer"
