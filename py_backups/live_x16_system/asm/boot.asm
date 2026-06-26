%include "asm/constants.asm"

[BITS 16]
[ORG 0x7C00]
BOOT:
mov [BOOT_DRIVE], Dl

xor AX, AX
mov DS, AX
mov ES, AX
mov FS, AX

; Stack boundary
mov AX, MEM_STACK_SEGM
mov SS, AX
mov AX, MEM_STACK_ADDR
mov SP, AX
mov BP, SP

; Clear carry flag
clc

; Load next available sector to 0x500
mov Ah, 0x02
; Single sector
mov Al, 1
; First head, first cylinder, second sector
mov Dh, 0
mov Ch, 0
mov Cl, 2
; 0x500
xor BX, BX
mov ES, BX
mov BX, 0x500
int 0x13

jc ERROR_READ

mov Dl, [BOOT_DRIVE]

; Jump to loaded code
jmp 0:0x500

ERROR_READ:
mov SI, .STR
call TTY_PRINT
jmp $

.STR: db "Error reading disk", 0

; Technically there are two copies of this function between the bootloader and main system
%include "asm/tty_print.asm"

BOOT_DRIVE: db 0

times 510 - ($-BOOT) db 0
dw 0xAA55

OS_START_DISK:
incbin "bin/sys.bin"