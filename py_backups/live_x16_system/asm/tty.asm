[BITS 16]

TTY_CLEAR:
pusha

; Clear terminal buffer
mov AX, 0xB800
mov ES, AX
mov AX, 0x0F00
mov DI, 0x0000
mov CX, 80 * 25
rep stosw
; Set cursor position
mov Ah, 0x02
xor BX, BX
xor DX, DX
int 0x10

popa
ret

; Print string at SI
; Moved to another file so i can have a copy of just this function in the bootloader
%include "asm/tty_print.asm"