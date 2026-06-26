[ORG 0x7e00]
[BITS 32]

%include "pm_segments.asm"

START:

; Set data segment registers
mov AX, DATA_SEG
mov SS, AX
mov DS, AX
mov ES, AX
mov FS, AX
mov GS, AX

; Set free stack
; 14 MiB
mov EBP, 0x00EFFFFF
mov ESP, EBP

lidt [IDT.DESCRIPTOR]
call INTDRIVER_PIC_INIT

;call DRAW_LINE
call START_MAIN_BIN

jmp $

TIMES (($-START+15) / 16) * 16 DB 0
%include "idt.asm"

%include "idt_jmp.asm"
%include "interrupt_calls.asm"
%include "interrupt_driver.asm"

TIMES 1024-($-START) DB 0

START_MAIN_BIN:
incbin "bin/main"

;TIMES 512 DB 0
TIMES (($-START+511) / 512) * 512 - ($-START) DB 0
