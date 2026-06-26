; Aligned with memory :3
[org 0x0]

DISK_START:

%include "kernel/idt_descriptor.asm"

[bits 32]
INT_JMPS:
%include "kernel/interrupt_handlers.asm"

; 0x2BF bytes of free space at [0x341-0x5FF]
; Pad out until next sector
times 0x600-($-DISK_START) db 0

[bits 16]
; Start at 0x600
BOOTLOADER_ESCAPE:

%include "kernel/bootloader_escape.asm"
%include "kernel/gdt_descriptor.asm"

; Pad out to next sector
times 0x800-($-DISK_START) db 0

;=========================;
;=== INIT SOME SYSTEMS ===;
;=========================;
[bits 32]
INIT_32:

mov AX, DATA_SEG
mov SS, AX
mov DS, AX
mov ES, AX
mov FS, AX
mov GS, AX
mov AX, CODE_SEG
mov CS, AX

; Reset stack
; Placing it over bootloader's previous memory >:3
mov EBP, (0x9FC0)
mov ESP, EBP

; Copy 3 sectors from (0xFFFF) to 0x0
mov ESI, 0xffff
mov EDI, 0x0
mov ECX, 0x600 / 4
rep movsd

; Load IDT
lidt [IDT.descriptor]
; Set Interrupt flag
sti

jmp $

mov Bl, 13
mov Bh, 15
call VGA_ENABLE_CURSOR

; Initiate the Programmable Interrupt Controller
; IRQ 0x0-0xf moved to 0x20-0x2F
mov Bl, 0x20
mov Bh, 0x28
call PIC_INIT

call PS2_INIT

;mov Al, NEWLINE_BYTE
;call T_PUT_CHAR

mov ESI, STR_CONFIRM
call T_PRINT_STR

; ====================================================== ;
; ==================== FUCK YOU <3 ===================== ;
; ====================================================== ;
START_32:

mov EAX, 0x8fffff8
call NOP_DELAY

call T_CLEAR

mov ESI, STR_TEST1
call T_PRINT_STR

jmp $

OS_TERMINAL_TAB_SIZE: db 8
OS_CURSOR: dw TTY_LINE_LENGTH * 3
OS_CURSOR_COLOR: db 0x0F
NUM_SPURIOUS: dw 0x0
STR_CONFIRM: db "YAYAYAYAYAYYYAYAYAY", NEWLINE_BYTE, 0x0
STR_TEST1: db "Successfully booted into protected mode !!1!!11!! :333 ", NEWLINE_BYTE, 0x0

%include "kernel/vga.asm"
%include "kernel/ps2_controller.asm"
%include "kernel/terminal.asm"
%include "kernel/string.asm"

%include "kernel/interrupt_routines.asm"

%include "kernel/scancode_lookup.asm"
%include "kernel/ascii_shift_lookup.asm"
%include "kernel/keyboard.asm"

; Delay for EAX iterations
NOP_DELAY:
	pushf
	push EAX
	
NOP_DELAY.loop:
	cmp EAX, 0
	je NOP_DELAY.end
	
	dec EAX
	jmp NOP_DELAY.loop
	
NOP_DELAY.end:
	pop EAX
	popf
	ret

; 1 Sector
KEYBOARD_BUFFER_BASE:
times 0x200 db 0
KEYBOARD_BUFFER_HEAD:

; Pad out kernel sectors
times (0x2800)-($-DISK_START) db 0

DISK_END: