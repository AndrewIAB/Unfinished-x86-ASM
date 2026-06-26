; Preparing boot in 32 bit mode

%define TTY_ADDR 0xb8000
%define KERNEL_START_ADDR 0x100000

[BITS 32]

START_32:

mov AX, DATA_SEG
mov DS, AX
mov SS, AX
mov ES, AX
mov FS, AX
mov GS, AX

mov AX, 0x0f00
mov CX, 80*25
mov EDI, TTY_ADDR
rep stosw

lidt [IDT_DESCRIPTOR]

call INTDRIVER_PIC_INIT

int 0

mov ESI, 0
mov EBX, 0
mov SI, [POTAT_STRS_PTR]
call PM_PRINT_STRING

jmp $

%include "pm_print.asm"
