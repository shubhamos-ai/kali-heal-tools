#!/usr/bin/env bash

echo "=============================="
echo "  Kali Linux Auto Heal Tool  "
echo "=============================="
echo ""

# Must be run as root
if [ "$EUID" -ne 0 ]; then
  echo "[!] Run this script as root (sudo)"
  exit 1
fi

echo "[+] Fixing dpkg interrupted installs..."
dpkg --configure -a

echo "[+] Fixing broken packages..."
apt --fix-broken install -y

echo "[+] Cleaning corrupt package cache..."
apt clean
apt autoclean

echo "[+] Removing unused packages..."
apt autoremove -y --purge

echo "[+] Resetting Kali Linux sources..."
cat > /etc/apt/sources.list << EOF
deb http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware
EOF

echo "[+] Updating package lists..."
apt update

echo "[+] Full system upgrade..."
apt full-upgrade -y

echo "[+] Rebuilding package database..."
apt install --reinstall dpkg apt -y

echo "[+] Reinstalling Kali base system..."
apt install --reinstall kali-linux-core kali-linux-default -y

echo "[+] Fixing missing firmware & drivers..."
apt install firmware-linux firmware-linux-nonfree firmware-realtek firmware-misc-nonfree -y

echo "[+] Fixing network tools..."
apt install --reinstall network-manager net-tools wireless-tools wpasupplicant rfkill -y

echo "[+] Reinstalling Bluetooth stack..."
apt install --reinstall bluez blueman -y

echo "[+] Resetting system services..."
systemctl daemon-reexec
systemctl daemon-reload

echo "[+] Restarting networking..."
systemctl restart NetworkManager || service networking restart

echo "[+] Checking filesystem health..."
fsck -Af -M || true

echo "[+] Clearing system junk..."
journalctl --vacuum-time=3d

echo ""
echo "======================================"
echo "  Kali Linux Repair Completed ✔"
echo "======================================"
echo ""
echo "Reboot recommended!"
