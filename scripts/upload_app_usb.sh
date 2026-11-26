#!/usr/bin/env bash
# ==============================================================================
# Script: upload_app_usb.sh
# Purpose: Direct Micro-USB firmware flasher for STM32 with Maple/STM32duino Bootloader.
#          Eliminates external programmers; relies solely on dfu-util over USB.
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
DFU="$SCRIPT_DIR/tools/dfu-util"
RESET_TOOL="$SCRIPT_DIR/tools/upload-reset"

BIN="$1"
PORT="$2"

echo -e "${CYAN}======================================================================${NC}"
echo -e "${BOLD}${CYAN}         STM32 Micro-USB Firmware Flasher (Maple DFU)                 ${NC}"
echo -e "${CYAN}======================================================================${NC}"

# If no binary specified, look for single .bin in the current working directory
if [ -z "$BIN" ]; then
    CANDIDATES=($(ls *.bin 2>/dev/null || true))
    if [ ${#CANDIDATES[@]} -eq 1 ]; then
        BIN="${CANDIDATES[0]}"
        echo -e "${GREEN}[*] Auto-selected binary: ${BOLD}$BIN${NC}"
    else
        echo -e "${RED}[ERROR] No firmware binary specified.${NC}"
        echo -e "Usage:   ${BOLD}$0 <path_to_firmware.bin> [optional_serial_port]${NC}"
        echo -e "Example: ${BOLD}$0 build/firmware.bin${NC}"
        exit 1
    fi
fi

if [ ! -f "$BIN" ]; then
    echo -e "${RED}[ERROR] Target binary not found: $BIN${NC}"
    exit 1
fi

# Detect active CDC Virtual COM Port if not explicitly provided
if [ -z "$PORT" ]; then
    PORT=$(ls /dev/ttyACM* 2>/dev/null | head -n 1 || true)
fi

# Step 1: Attempt automated software reset into DFU mode via 1200 bps touch
if [ -n "$PORT" ] && [ -e "$PORT" ]; then
    echo -e "${YELLOW}[*] Found active USB Serial port: ${BOLD}$PORT${NC}"
    echo -e "${YELLOW}[*] Triggering software jump to DFU bootloader (1200 baud touch)...${NC}"
    stty -F "$PORT" 1200 hupcl 2>/dev/null || true
    if [ -x "$RESET_TOOL" ]; then
        "$RESET_TOOL" "$PORT" 50 2>/dev/null || true
    fi
    sleep 0.5
fi

# Step 2: Poll for Maple DFU device (Vendor ID 1eaf : Product ID 0003)
echo -e "${CYAN}[*] Waiting for DFU device (1eaf:0003)...${NC}"
DFU_FOUND=0

for i in {1..25}; do
    if lsusb -d 1eaf:0003 >/dev/null 2>&1; then
        DFU_FOUND=1
        break
    fi
    if [ "$i" -eq 3 ]; then
        echo -e "${YELLOW}[i] If the device does not reset automatically, press the physical ${BOLD}RESET${NC}${YELLOW} button on the board...${NC}"
    fi
    sleep 0.3
done

if [ "$DFU_FOUND" -ne 1 ]; then
    echo -e "${RED}[ERROR] STM32 DFU device not detected.${NC}"
    echo -e "Check your USB cable connection or press RESET on the board and try again."
    exit 1
fi

echo -e "${GREEN}[*] DFU device detected! Flashing firmware: ${BOLD}$(basename "$BIN")${NC}..."
echo ""

# Alt 2 is standard user application flash memory (0x08002000)
if "$DFU" -d 1eaf:0003 -a 2 -D "$BIN" -R; then
    echo ""
    echo -e "${GREEN}======================================================================${NC}"
    echo -e "${BOLD}${GREEN}[SUCCESS] Firmware successfully uploaded and executed!${NC}"
    echo -e "${GREEN}======================================================================${NC}"
    echo -e "The board will reset and start executing your application."
    echo -e "If your firmware implements USB-CDC, it will appear as /dev/ttyACM* momentarily."
else
    echo ""
    echo -e "${RED}======================================================================${NC}"
    echo -e "${RED}[ERROR] dfu-util failed to transfer binary.${NC}"
    echo -e "If this is a permission error, run: ${BOLD}sudo ./scripts/setup_udev_rules.sh${NC}"
    echo -e "${RED}======================================================================${NC}"
    exit 1
fi
