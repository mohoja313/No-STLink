# STM32 Blue Pill Micro-USB Workflow (ST-Link Free)

![Say Bye to ST-Link](banner.jpg)

A standalone toolkit to program and debug **STM32F103C8T6 (Blue Pill)** boards using only a standard **Micro-USB cable**.

---

## Overview

STM32 microcontrollers include a factory ROM bootloader accessible over serial (UART1). By flashing the **STM32duino (Maple) DFU Bootloader** once via UART, the board gains direct USB programming and serial monitoring capabilities.

### Flash Memory Layout

```
0x08000000 +-----------------------------------+
           | Maple DFU Bootloader (8 KB)       |
0x08002000 +-----------------------------------+
           | User Application Firmware (56 KB) |
0x08010000 +-----------------------------------+
```

---

## Directory Structure

* `binaries/`: Pre-compiled Maple bootloader binaries for Blue Pill boards (PC13, PB12).
* `tools/`: Host utilities (`dfu-util`, `stm32flash`, udev rules).
* `scripts/`: Automated shell scripts for setup, initial bootloader flashing, and USB uploads.
* `templates/`: Minimal C example, startup file, Makefile, and linker script configured for the `0x08002000` offset.

---

## Quick Start

### 1. Configure Linux USB Permissions
Allow non-root USB flashing and serial access:
```bash
sudo ./scripts/setup_udev_rules.sh
```

### 2. One-Time Bootloader Installation (UART)
Connect any common USB-to-TTL adapter to the Blue Pill:

| USB-TTL Adapter | STM32 Blue Pill |
| :--- | :--- |
| **3.3V** | **3.3V** |
| **GND** | **GND** |
| **TXD** | **PA10** (RX1) |
| **RXD** | **PA9** (TX1) |

1. Move the **BOOT0** jumper to **1** (keep **BOOT1** at **0**).
2. Press the onboard **RESET** button.
3. Run the flash script:
   ```bash
   ./scripts/flash_bootloader_uart.sh
   ```
4. Once completed, set **BOOT0** back to **0** and unplug the UART adapter.

*(Note: If an ST-Link is available, `./scripts/flash_bootloader_stlink.sh` can be used instead).*

### 3. Upload User Code via Micro-USB
Connect the board directly to your computer using a Micro-USB cable:
```bash
./scripts/upload_app_usb.sh <path_to_binary.bin>
```
The script sends an automatic reset pulse (1200 baud touch) to switch into DFU mode and writes the binary using `dfu-util`.

---

## Application Configuration

When compiling code for this bootloader, user applications must be offset by 8 KB:

1. **Linker Script (`.ld`):**
   ```ld
   FLASH (rx) : ORIGIN = 0x08002000, LENGTH = 56K
   ```
2. **Vector Table Relocation (in `main.c` or `SystemInit`):**
   ```c
   SCB->VTOR = 0x08002000;
   ```
3. **Arduino IDE / Arduino CLI:**
   * Board: `Generic STM32F103C series`
   * Upload Method: `STM32duino DFU / Maple DFU Bootloader 2.0`

---

## Hardware Note (USB D+ Pull-Up)

Some third-party Blue Pill clones use an incorrect pull-up resistor (4.7kΩ or 10kΩ instead of 1.5kΩ) on pin `PA12` (USB D+). If the USB port does not enumerate when plugged in, connect an external 1.5kΩ resistor between `PA12` and `3.3V`.
