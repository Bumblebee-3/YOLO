#!/bin/bash

echo "Starting system cleanup..."

PRE_CLEAN=$(df / --output=used | tail -n 1)


orphans=$(pacman -Qdtq)
[ -n "$orphans" ] && sudo pacman -Rns --noconfirm $orphans
sudo paccache -rk2     # keep 2 versions of installed packages
sudo paccache -ruk0    # remove cached files of uninstalled packages

sudo journalctl --vacuum-time=2weeks
# flatpak uninstall --unused -y


# Calculate difference
POST_CLEAN=$(df / --output=used | tail -n 1)
SAVED_KB=$((PRE_CLEAN - POST_CLEAN))
SAVED_MB=$(echo "scale=2; $SAVED_KB / 1024" | bc)

echo "---------------------------------------"
echo "Cleanup complete!"
echo "Total storage cleared: ${SAVED_MB} MB"
echo "---------------------------------------"

read -p "Do you want to manually inspect with ncdu? (y/N): " choice

if [[ "$choice" =~ ^[Yy]$ ]]; then
    sudo ncdu -x /
else
    echo "Exiting..."
    exit 0
fi
