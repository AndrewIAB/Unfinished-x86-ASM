[BITS 32]
[ORG 0x7E00]

CODE_SEG equ 8
DATA_SEG equ 16

BOOTLOADER_START:

mov AX, DATA_SEG
mov DS, AX
mov ES, AX
mov FS, AX
mov GS, AX
mov SS, AX

call TTY_CLEAR

; Print number of smaps
mov EBX, HEX_WORD_TO_STR.STR
mov AX, [0x500]
call HEX_WORD_TO_STR
call TTY_PRINT

; Newline
mov al, 0xA
call TTY_PRINT_CHAR

call PRINT_SMAPS

; Newline
mov al, 0xA
call TTY_PRINT_CHAR

mov EBX, INIT_ATA_STR
call TTY_PRINT

call ATA_INIT

mov EBX, ATTEMPTING_READ_STR
call TTY_PRINT

; Read sector 0
mov EAX, 0
call ATA_READ_SECTOR

mov EBX, DONE_READ_STR
call TTY_PRINT

mov EBX, GOT_STR
call TTY_PRINT

mov AX, [ATA_DRIVER_SECTOR_BUFFER]
mov EBX, HEX_WORD_TO_STR.STR
call HEX_WORD_TO_STR
call TTY_PRINT

mov al, 0xA
call TTY_PRINT_CHAR

mov EBX, ATTEMPTING_READ_STR
call TTY_PRINT

; Read block 0 to 0x10000
mov EDI, 0x10000
mov EAX, 0
call ATA_READ_BLOCK

mov EBX, DONE_READ_STR
call TTY_PRINT

mov EBX, GOT_STR
call TTY_PRINT

mov EAX, [0x10000]
mov EBX, HEX_DWORD_TO_STR.STR
call HEX_DWORD_TO_STR
call TTY_PRINT

; Get reserved sectors

; Test for enough memory after 0x10000 for kernel core
; Loop over all restricted memory and fail if overlapping (0x10000, 0x10000+KERNEL_SIZE)
; Then, check that largest usable memory is greater than 0x30000+KERNEL_SIZE

; Read kernel to 0x10000

; Jump to kernel

jmp $

GOT_STR: db "GOT: ", 0
INIT_ATA_STR: db "Initiating ATA driver", 0xA, 0
ATTEMPTING_READ_STR: db "Attempting to read from disk", 0xA, 0
DONE_READ_STR: db "Done reading from disk", 0xA, 0

%include "asm/bootloader/boot_print.asm"
%include "asm/bootloader/boot_string.asm"
%include "asm/bootloader/boot_smap.asm"
%include "asm/bootloader/boot_ata.asm"

times 0xA00 - ($-BOOTLOADER_START) db 0xC
db 0xAA