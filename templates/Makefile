# ==============================================================================
# Makefile: Example Build & Flash Pipeline for STM32F103 (Maple Bootloader)
# ==============================================================================

TARGET = blink_example
BUILD_DIR = build

CC = arm-none-eabi-gcc
OBJCOPY = arm-none-eabi-objcopy
SIZE = arm-none-eabi-size

CFLAGS = -mcpu=cortex-m3 -mthumb -O2 -Wall -g -DSTM32F103xB
LDFLAGS = -Tstm32f103c8t6_maple.ld -nostartfiles -Wl,--gc-sections -Wl,-Map=$(BUILD_DIR)/$(TARGET).map

SRCS = main_example.c startup_stm32f103c8.c
OBJS = $(addprefix $(BUILD_DIR)/, $(SRCS:.c=.o))

all: $(BUILD_DIR)/$(TARGET).bin

$(BUILD_DIR)/%.o: %.c | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/$(TARGET).elf: $(OBJS)
	$(CC) $(CFLAGS) $(OBJS) $(LDFLAGS) -o $@
	$(SIZE) $@

$(BUILD_DIR)/$(TARGET).bin: $(BUILD_DIR)/$(TARGET).elf
	$(OBJCOPY) -O binary $< $@
	@echo "Build complete: $@"

$(BUILD_DIR):
	mkdir -p $@

clean:
	rm -rf $(BUILD_DIR)

upload: $(BUILD_DIR)/$(TARGET).bin
	../scripts/upload_app_usb.sh $(BUILD_DIR)/$(TARGET).bin

.PHONY: all clean upload
