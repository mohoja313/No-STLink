#!/usr/bin/env bash
# ==============================================================================
# Script: flash_bootloader_uart.sh
# Purpose: One-time flashing of STM32duino (Maple) Bootloader onto a factory-fresh
#          STM32F103 (Blue Pill) using a standard USB-to-UART adapter (No ST-LINK needed).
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
STM32FLASH="$SCRIPT_DIR/tools/stm32flash"
BOOTLOADER="${2:-$SCRIPT_DIR/binaries/generic_boot20_pc13.bin}"
PORT="$1"

echo -e "${CYAN}======================================================================${NC}"
echo -e "${BOLD}${CYAN}   STM32F103 One-Time Bootloader Flasher via UART (ST-LINK Free)      ${NC}"
echo -e "${CYAN}======================================================================${NC}"

# Hardware wiring guide
echo -e "${YELLOW}Wiring Guide (USB-TTL Adapter <-> STM32 Blue Pill):${NC}"
echo -e "  [USB-TTL]            [STM32 Blue Pill]"
echo -e "    3.3V       <--->      3.3V"
echo -e "    GND        <--->      GND"
echo -e "    TXD        <--->      PA10 (RX1)"
echo -e "    RXD        <--->      PA9  (TX1)"
echo ""
echo -e "${YELLOW}Jumper Configuration:${NC}"
echo -e "  * Set ${BOLD}BOOT0${NC} jumper to ${BOLD}1${NC} (position towards the header pins)."
echo -e "  * Keep ${BOLD}BOOT1${NC} jumper at ${BOLD}0${NC} (default)."
echo -e "  * Press the ${BOLD}RESET${NC} button once after changing jumpers."
echo -e "${CYAN}----------------------------------------------------------------------${NC}"

# Auto-detect serial port if not provided
if [ -z "$PORT" ]; then
    DETECTED_PORTS=($(ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null || true))
    if [ ${#DETECTED_PORTS[@]} -eq 1 ]; then
        PORT="${DETECTED_PORTS[0]}"
        echo -e "${GREEN}[*] Auto-detected serial port: ${BOLD}$PORT${NC}"
    elif [ ${#DETECTED_PORTS[@]} -gt 1 ]; then
        echo -e "${YELLOW}[!] Multiple serial ports detected:${NC}"
        select p in "${DETECTED_PORTS[@]}"; do
            PORT="$p"
            break
        done
    else
        echo -e "${RED}[ERROR] No USB-to-UART adapter detected (/dev/ttyUSB* or /dev/ttyACM*).${NC}"
        echo -e "Usage: $0 [port] [bootloader_bin]"
        echo -e "Example: $0 /dev/ttyUSB0"
        exit 1
    fi
fi

if [ ! -e "$PORT" ]; then
    echo -e "${RED}[ERROR] Specified port does not exist: $PORT${NC}"
    exit 1
fi

if [ ! -f "$BOOTLOADER" ]; then
    echo -e "${RED}[ERROR] Bootloader binary not found: $BOOTLOADER${NC}"
    exit 1
fi

echo -e "${CYAN}[*] Target Port:       ${BOLD}$PORT${NC}"
echo -e "${CYAN}[*] Bootloader Binary: ${BOLD}$(basename "$BOOTLOADER")${NC}"
echo -e "${YELLOW}[*] Flashing bootloader to 0x08000000...${NC}"
echo ""

if "$STM32FLASH" -w "$BOOTLOADER" -v -g 0x08000000 "$PORT"; then
    echo ""
    echo -e "${GREEN}======================================================================${NC}"
    echo -e "${BOLD}${GREEN}[SUCCESS] Bootloader installed successfully!${NC}"
    echo -e "${GREEN}======================================================================${NC}"
    echo -e "${BOLD}Next Steps:${NC}"
    echo -e "  1. Move the ${BOLD}BOOT0${NC} jumper back to ${BOLD}0${NC} (normal boot)."
    echo -e "  2. Disconnect the USB-to-UART adapter."
    echo -e "  3. Connect a standard ${BOLD}Micro-USB cable${NC} directly to the Blue Pill."
    echo -e "  4. The on-board LED (PC13) will blink rapidly for 3s (DFU mode)."
    echo -e "  5. You're ready! From now on, you only need the Micro-USB cable."
    echo -e "${GREEN}======================================================================${NC}"
else
    echo ""
    echo -e "${RED}======================================================================${NC}"
    echo -e "${RED}[ERROR] Flashing failed!${NC}"
    echo -e "Troubleshooting checklist:"
    echo -e "  1. Ensure BOOT0 is set to 1 before pressing RESET."
    echo -e "  2. Verify TX/RX crossed wiring: Adapter TX -> PA10, Adapter RX -> PA9."
    echo -e "  3. Check Linux permissions (run 'sudo ./scripts/setup_udev_rules.sh' or use sudo)."
    echo -e "${RED}======================================================================${NC}"
    exit 1
fi
