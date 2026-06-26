[ORG 0x8000]

%define DATA_SEG 8
%define CODE_SEG 16

[BITS 16]
BOOTLOADER_START:
; Clear interupts
cli
; Load GDT
lgdt [GDT.DESCRIPTOR]

; Set control register
mov EAX, CR0
or EAX, 0x1
mov CR0, EAX

jmp CODE_SEG:PM_START

TIMES 0x200 - ($-BOOTLOADER_START) DB 0

GDT:
; NULL
DD 0
DD 0
; KERNAL DATA
DW 0xffff ; Limit 0-15
DW 0x0000 ; Base 0-15
DB 0x0000 ; Base 16-23
DB 0b10010010 ; Access byte
DB 0b11001111 ; Limit 16-19 + Flags 0-3
DB 0x00 ; Base 24-31
; KERNAL CODE
DW 0xffff
DW 0x0000
DB 0x0000
DB 0b10011010
DB 0b11001111
DB 0x00

.DESCRIPTOR:
DW GDT.DESCRIPTOR - GDT - 1 ; Size minus 1
DD GDT

[BITS 32]
PM_START:

mov AX, 0x0f41
mov [0xb8000], AX
jmp $

%include "d_ata_pio.asm"

TIMES 0x600 - ($-BOOTLOADER_START) DB 0
