/* ==============================================================================
 * Linker Script: STM32F103C8T6 with STM32duino / Maple Bootloader
 * 
 * Flash Layout:
 *   0x08000000 - 0x08001FFF (8 KB)  : Reserved for Maple DFU Bootloader
 *   0x08002000 - 0x0800FFFF (56 KB) : User Application (Text + Data)
 *   0x20000000 - 0x20004FFF (20 KB) : SRAM
 * ============================================================================== */

ENTRY(Reset_Handler)

_estack = ORIGIN(RAM) + LENGTH(RAM);

MEMORY
{
  RAM   (xrw) : ORIGIN = 0x20000000, LENGTH = 20K
  FLASH (rx)  : ORIGIN = 0x08002000, LENGTH = 56K
}

SECTIONS
{
  /* Interrupt Vector Table */
  .isr_vector :
  {
    . = ALIGN(4);
    KEEP(*(.isr_vector))
    . = ALIGN(4);
  } > FLASH

  /* Program Code and Read-Only Data */
  .text :
  {
    . = ALIGN(4);
    *(.text)
    *(.text*)
    *(.rodata)
    *(.rodata*)
    *(.glue_7)
    *(.glue_7t)
    . = ALIGN(4);
    _etext = .;
  } > FLASH

  /* Initialized Data (loaded into RAM at boot) */
  _sidata = LOADADDR(.data);

  .data :
  {
    . = ALIGN(4);
    _sdata = .;
    *(.data)
    *(.data*)
    . = ALIGN(4);
    _edata = .;
  } > RAM AT > FLASH

  /* Uninitialized Data (Zeroed at boot) */
  .bss :
  {
    . = ALIGN(4);
    _sbss = .;
    *(.bss)
    *(.bss*)
    *(COMMON)
    . = ALIGN(4);
    _ebss = .;
  } > RAM

  /* Discard debugging and architecture-specific sections */
  /DISCARD/ :
  {
    *(.ARM.attributes*)
    *(.comment)
  }
}
