; Bootloader / Master boot record

; Round to the nearest whole sector
%define BOOTLOADER_SECTORS (FILE_END - START + 511) / 512 - 1

%define DATA_SEG 8
%define CODE_SEG 16

%include "bin/pm_bootloader.inc"

[BITS 16]
[ORG 0x7c00]

START:

mov AX, 0
mov DS, AX
mov SS, AX
mov ES, AX
mov FS, AX
mov GS, AX

mov [BOOT_DRIVE], Dl

mov AX, 0x7bff
mov SP, AX
mov BP, AX
mov AX, 0x00
mov SS, AX

; Hide cursor
mov Ah, 0x01
mov CX, 0x2607
int 0x10

mov SI, DISK_STR
call BIOS_PRINT_STRING
mov Bl, [BOOT_DRIVE]
call BIOS_PRINT_BYTE
mov SI, NEWLINE_STR
call BIOS_PRINT_STRING

mov SI, READ_STR_1
call BIOS_PRINT_STRING
mov Bl, BOOTLOADER_SECTORS
call BIOS_PRINT_BYTE
mov SI, READ_STR_2
call BIOS_PRINT_STRING

mov Al, BOOTLOADER_SECTORS
mov Dl, [BOOT_DRIVE]
mov BX, 0
mov ES, BX
mov BX, 0x7e00
call BIOS_READ_SECTORS_SMALL

jc ERROR_CALL

cmp Al, BOOTLOADER_SECTORS
jne ERROR_CALL

mov Bl, Al
call BIOS_PRINT_BYTE
mov SI, READ_STR_3
call BIOS_PRINT_STRING

; Select random line
; Get bios time in clock ticks since midnight
mov AX, 0
int 0x1a

mov AX, DX
and AX, 0b111 ; Equ to AX % 8
SHL AX, 1 ; Mul by 2 since each address is 2 bytes long
mov BX, POTAT_STRS
add BX, AX

mov BX, [BX]
mov [POTAT_STRS_PTR], BX

; Clear interupts
cli
; Load GDT
lgdt [GDT_DESCRIPTOR]

; Set control register
mov EAX, CR0
or EAX, 0x1
mov CR0, EAX

; Jump into code segment
jmp CODE_SEG:START_32

ERROR_CALL:
mov SI, ERROR_STR
call BIOS_PRINT_STRING
mov BX, AX
call BIOS_PRINT_WORD
jmp $

BOOT_DRIVE:
db 0

NEWLINE_STR:
db 0xa, 0xd, 0

ERROR_STR:
db "An error occurred !!!", 0xa, 0xd, 0

DISK_STR:
db "Booting from disk ", 0

READ_STR_1:
db "Reading ", 0
READ_STR_2:
db " sectors from boot disk", 0xa, 0xd, 0
READ_STR_3:
db " successfully read", 0xa, 0xd, 0xa, 0xd, 0

%include "bios_calls.asm"

TIMES 510 - ($-START) DB 0x0
DW 0xaa55

;%include "pm_bootloader.asm"

incbin "bin/pm_bootloader.asmbin"

FILE_END:

; Pad to nearest whole sector
TIMES (BOOTLOADER_SECTORS + 1) * 512 - (FILE_END-START) DB 0
