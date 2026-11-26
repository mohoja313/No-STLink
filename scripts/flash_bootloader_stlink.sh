#!/usr/bin/env bash
# ==============================================================================
# Script: flash_bootloader_stlink.sh
# Purpose: Flash the STM32duino (Maple) Bootloader using an ST-LINK (if available).
# ==============================================================================

set -e

# Terminal Colors
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BOOTLOADER="${1:-$SCRIPT_DIR/binaries/generic_boot20_pc13.bin}"

echo -e "${CYAN}======================================================================${NC}"
echo -e "${BOLD}${CYAN}      STM32F103 Bootloader Flasher via ST-LINK Programmer            ${NC}"
echo -e "${CYAN}======================================================================${NC}"

if [ ! -f "$BOOTLOADER" ]; then
    echo -e "${RED}[ERROR] Bootloader binary not found: $BOOTLOADER${NC}"
    exit 1
fi

echo -e "${YELLOW}[*] Target Bootloader: ${BOLD}$(basename "$BOOTLOADER")${NC}"

if command -v st-flash >/dev/null 2>&1; then
    echo -e "${YELLOW}[*] Using st-flash...${NC}"
    st-flash write "$BOOTLOADER" 0x8000000
elif command -v openocd >/dev/null 2>&1; then
    echo -e "${YELLOW}[*] Using OpenOCD...${NC}"
    openocd -f interface/stlink.cfg -f target/stm32f1x.cfg -c "program $BOOTLOADER 0x08000000 verify reset exit"
else
    echo -e "${RED}[ERROR] Neither 'st-flash' nor 'openocd' utility was found on your system.${NC}"
    echo -e "You can install stlink via your package manager:"
    echo -e "  Debian/Ubuntu: ${YELLOW}sudo apt install stlink-tools${NC}"
    echo -e "  Fedora:        ${YELLOW}sudo dnf install stlink${NC}"
    echo -e "  Arch Linux:    ${YELLOW}sudo pacman -S stlink${NC}"
    echo ""
    echo -e "Or simply flash without ST-LINK using a USB-TTL adapter:"
    echo -e "  ${YELLOW}./scripts/flash_bootloader_uart.sh${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}======================================================================${NC}"
echo -e "${BOLD}${GREEN}[SUCCESS] Bootloader written to 0x08000000!${NC}"
echo -e "You can now disconnect the ST-LINK and use a standard Micro-USB cable."
echo -e "${GREEN}======================================================================${NC}"
