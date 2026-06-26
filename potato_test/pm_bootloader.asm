[BITS 32]
[ORG 0x7e00]

%define DATA_SEG 8
%define CODE_SEG 16

PM_BOOTLOADER_START:

; Padded to fill 0x7e00-0x7fff
%include "idt_jmp.asm"

; Starts at address 0x8000
%include "boot_data.asm"

%include "interrupt_calls.asm"

%include "boot_pm.asm"
%include "interrupt_driver.asm"
