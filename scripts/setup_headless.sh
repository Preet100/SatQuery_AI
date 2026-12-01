#!/usr/bin/env bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "============================================================"
echo "SatQuery AI 24/7 Headless Server Configuration"
echo "============================================================"

# 1. Check Linger
echo "[1] Checking User Lingering..."
if loginctl show-user arc | grep -q "Linger=yes"; then
    echo "    [OK] Linger is active for user 'arc'."
else
    echo "    [+] Enabling user lingering..."
    loginctl enable-linger arc
    echo "    [OK] User lingering enabled."
fi

# 2. Check if running with root/sudo for system-level configurations
if [ "$EUID" -ne 0 ]; then
    echo ""
    echo "[2] System-Level Headless Configuration (Requires sudo):"
    echo "    To complete proper headless setup, run:"
    echo "    sudo $DIR/scripts/setup_headless.sh"
    echo ""
    echo "    Or run these commands directly:"
    echo "    1) Mask sleep targets (prevents sleep/suspend/hibernate):"
    echo "       sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target"
    echo ""
    echo "    2) Configure logind to ignore lid closing and power key:"
    echo "       sudo mkdir -p /etc/systemd/logind.conf.d"
    echo "       echo -e '[Login]\nHandleLidSwitch=ignore\nHandleLidSwitchExternalPower=ignore\nHandleLidSwitchDocked=ignore\nLidSwitchIgnoreInhibited=no\nIdleAction=ignore\nHandlePowerKey=ignore\nHandlePowerKeyLongPress=poweroff' | sudo tee /etc/systemd/logind.conf.d/99-headless.conf"
    echo "       sudo systemctl restart systemd-logind"
    echo ""
    echo "    3) Enable SSH Server for remote management:"
    echo "       sudo systemctl enable --now sshd.service"
    echo "============================================================"
    exit 0
fi

# Root configuration
echo "[2] Applying System-Level Headless Policies..."

# A) Mask sleep & suspend targets
echo "    [+] Masking sleep, suspend, and hibernate targets..."
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target

# B) Configure logind
echo "    [+] Writing /etc/systemd/logind.conf.d/99-headless.conf..."
mkdir -p /etc/systemd/logind.conf.d
cat << 'LOGIND_EOF' > /etc/systemd/logind.conf.d/99-headless.conf
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
LidSwitchIgnoreInhibited=no
IdleAction=ignore
HandlePowerKey=ignore
HandlePowerKeyLongPress=poweroff
LOGIND_EOF

# C) Enable SSH
echo "    [+] Enabling and starting OpenSSH server..."
systemctl enable --now sshd.service

# D) Restart logind safely
echo "    [+] Reloading systemd daemon and logind..."
systemctl daemon-reload
systemctl restart systemd-logind

echo ""
echo "============================================================"
echo "[OK] Laptop is now configured as a 100% proper headless server!"
echo "     - Closing lid will NEVER sleep or suspend the system."
echo "     - All sleep & hibernate targets are masked."
echo "     - OpenSSH server is enabled and running."
echo "     - SatQuery AI starts automatically on boot."
echo "============================================================"
