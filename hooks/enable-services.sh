#!/usr/bin/env bash
set -euo pipefail
backup="/var/backups/yolo/$1"
sudo install -d -m 0700 "$backup"
# Record boot selection before systemctl changes its aliases.
{
    echo "default-target $(systemctl get-default)"
    echo "display-manager $(readlink /etc/systemd/system/display-manager.service || echo none)"
    for unit in sddm NetworkManager bluetooth; do
        echo "$unit $(systemctl is-enabled "$unit.service" 2>/dev/null || true)"
    done
    echo "ydotool(user) $(systemctl --user is-enabled ydotool.service 2>/dev/null || true)"
} | sudo tee "$backup/service-state.txt" >/dev/null
# Switching display managers takes effect at the next boot.
sudo systemctl enable --force sddm.service
sudo systemctl set-default graphical.target
systemctl --user daemon-reload
if [[ -e "$HOME/.config/yolo/touch" ]]; then systemctl --user enable ydotool.service; fi
if [[ -e "$HOME/.config/yolo/magicPods" ]]; then
    if command -v yolo-magicpodscore >/dev/null 2>&1; then
        systemctl --user enable --now yolo-magicpodscore.service
    else
        echo "YOLO: Skipping MagicPodsCore service; its package is not installed."
    fi
fi
# Preserve existing network management on installed desktops.
if ! systemctl is-enabled --quiet iwd.service && ! systemctl is-enabled --quiet systemd-networkd.service; then
    sudo systemctl enable NetworkManager.service
fi
sudo systemctl enable bluetooth.service
