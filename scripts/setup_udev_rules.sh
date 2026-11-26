#!/usr/bin/env bash
# ==============================================================================
# Script: setup_udev_rules.sh
# Purpose: Configure Linux udev rules for STM32duino (Maple) DFU & CDC Serial
# Enables seamless non-root USB flashing and serial monitoring without sudo.
# ==============================================================================

set -e

# Terminal colors
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RULES_SRC="$SCRIPT_DIR/tools/45-maple.rules"
RULES_DEST="/etc/udev/rules.d/45-maple.rules"

echo -e "${CYAN}======================================================================${NC}"
echo -e "${CYAN}      STM32 Maple USB udev Configuration (Non-Root Access Setup)      ${NC}"
echo -e "${CYAN}======================================================================${NC}"

if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[ERROR] This script requires administrative privileges.${NC}"
    echo -e "Please re-run with sudo:"
    echo -e "  ${YELLOW}sudo $0${NC}"
    exit 1
fi

if [ ! -f "$RULES_SRC" ]; then
    echo -e "${RED}[ERROR] Source rule file not found: $RULES_SRC${NC}"
    exit 1
fi

echo -e "${YELLOW}[*] Installing udev rules to $RULES_DEST...${NC}"
cp "$RULES_SRC" "$RULES_DEST"
chmod 644 "$RULES_DEST"

echo -e "${YELLOW}[*] Reloading system udev daemon and triggering rules...${NC}"
udevadm control --reload-rules
udevadm trigger

# Add current active user to dialout/uucp groups if needed
TARGET_USER="${SUDO_USER:-$USER}"
if [ -n "$TARGET_USER" ] && [ "$TARGET_USER" != "root" ]; then
    for grp in dialout uucp; do
        if getent group "$grp" >/dev/null 2>&1; then
            usermod -aG "$grp" "$TARGET_USER" 2>/dev/null || true
        fi
    done
fi

echo -e "${GREEN}======================================================================${NC}"
echo -e "${GREEN}[SUCCESS] USB udev rules installed successfully!${NC}"
echo -e "You can now upload firmware and communicate via Micro-USB without sudo."
echo -e "${GREEN}======================================================================${NC}"
