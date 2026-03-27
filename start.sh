#!/usr/bin/env bash

# ==============================
#   Kali Linux Auto Heal Tool
#        Advanced Edition
# ==============================

LOG_FILE="/var/log/kali-auto-heal.log"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# Logging function
log() {
  echo -e "$1" | tee -a "$LOG_FILE"
}

# Step function
step() {
  log "\n${CYAN}[*] $1...${NC}"
}

# Success
success() {
  log "${GREEN}[✔] $1${NC}"
}

# Error
error() {
  log "${RED}[✘] $1${NC}"
}

# Root check
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[!] Run this script as root (sudo)${NC}"
  exit 1
fi

clear
log "${YELLOW}==============================${NC}"
log "${YELLOW}  Kali Linux Auto Heal Tool  ${NC}"
log "${YELLOW}==============================${NC}"

log "\n${CYAN}Logging to: $LOG_FILE${NC}"

# Confirm execution
read -p "⚠️ This will modify your system. Continue? (y/N): " confirm
[[ "$confirm" != "y" && "$confirm" != "Y" ]] && exit 0

# ==============================
# START PROCESS
# ==============================

step "Fixing dpkg interrupted installs"
dpkg --configure -a && success "dpkg fixed" || error "dpkg issues remain"

step "Fixing broken packages"
apt --fix-broken install -y && success "Broken packages fixed" || error "Failed to fix packages"

step "Cleaning package cache"
apt clean && apt autoclean && success "Cache cleaned"

step "Removing unused packages"
apt autoremove -y --purge && success "Unused packages removed"

step "Resetting Kali sources.list"
cat > /etc/apt/sources.list << EOF
deb http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware
EOF
success "Sources reset"

step "Updating package lists"
apt update && success "APT updated" || error "APT update failed"

step "Full system upgrade"
apt full-upgrade -y && success "System upgraded" || error "Upgrade issues"

step "Reinstalling package managers"
apt install --reinstall dpkg apt -y && success "dpkg & apt rebuilt"

step "Reinstalling Kali base system"
apt install --reinstall kali-linux-core kali-linux-default -y && success "Core system restored"

step "Installing firmware & drivers"
apt install firmware-linux firmware-linux-nonfree firmware-realtek firmware-misc-nonfree -y \
&& success "Firmware installed"

step "Fixing network stack"
apt install --reinstall network-manager net-tools wireless-tools wpasupplicant rfkill -y \
&& success "Network tools fixed"

step "Fixing Bluetooth"
apt install --reinstall bluez blueman -y && success "Bluetooth restored"

step "Resetting system services"
systemctl daemon-reexec
systemctl daemon-reload
success "Systemd reset"

step "Restarting networking"
systemctl restart NetworkManager || service networking restart
success "Networking restarted"

step "Filesystem check (safe mode)"
fsck -Af -M || true
success "Filesystem checked"

step "Cleaning logs (last 3 days kept)"
journalctl --vacuum-time=3d && success "Logs cleaned"

# ==============================
# DONE
# ==============================

log "\n${GREEN}======================================${NC}"
log "${GREEN}  Kali Linux Repair Completed ✔${NC}"
log "${GREEN}======================================${NC}"

log "\n${YELLOW}📌 Recommended: Reboot your system${NC}"

read -p "🔁 Reboot now? (y/N): " reboot_now
if [[ "$reboot_now" == "y" || "$reboot_now" == "Y" ]]; then
  reboot
else
  log "${CYAN}Reboot skipped. Please reboot manually later.${NC}"
fi
