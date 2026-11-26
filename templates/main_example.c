/**
 * ==============================================================================
 * Project: Minimal Bare-Metal Blink for STM32F103 (Maple Bootloader)
 * Description: Demonstrates proper Vector Table Relocation (VTOR) required
 *              when running user firmware alongside an 8 KB flash bootloader.
 * Target: STM32F103C8T6 (Blue Pill) - PC13 LED
 * ==============================================================================
 */

#include <stdint.h>

/* ARM Cortex-M3 Core System Control Block */
#define SCB_VTOR       (*((volatile uint32_t *)0xE000ED08))

/* STM32F103 Peripheral Base Addresses */
#define RCC_APB2ENR    (*((volatile uint32_t *)0x40021018))
#define GPIOC_CRH      (*((volatile uint32_t *)0x40011004))
#define GPIOC_ODR      (*((volatile uint32_t *)0x4001100C))

/* Simple Busy-Wait Delay */
static void delay_cycles(volatile uint32_t count) {
    while (count--) {
        __asm__("nop");
    }
}

int main(void) {
    /* -------------------------------------------------------------------------
     * 1. CRITICAL: Vector Table Relocation
     * -------------------------------------------------------------------------
     * Because the Maple DFU Bootloader occupies the first 8 KB of flash memory
     * (0x08000000 - 0x08001FFF), user application code is loaded at 0x08002000.
     * We MUST update SCB->VTOR so the CPU fetches interrupt and exception 
     * handlers from our application's vector table rather than the bootloader's.
     * ------------------------------------------------------------------------- */
    SCB_VTOR = 0x08002000;

    /* Enable Clock for GPIOC peripheral */
    RCC_APB2ENR |= (1 << 4);

    /* Configure PC13 as General Purpose Output (Push-Pull, 2MHz max speed) */
    GPIOC_CRH &= ~(0x0F << 20);
    GPIOC_CRH |=  (0x02 << 20);

    /* Main Superloop: Toggle PC13 LED */
    while (1) {
        GPIOC_ODR ^= (1 << 13);
        delay_cycles(1200000);
    }

    return 0;
}
