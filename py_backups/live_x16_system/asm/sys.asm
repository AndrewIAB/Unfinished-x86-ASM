%include "asm/constants.asm"

[BITS 16]
[ORG 0x500]

; I'm loading the rest from this first sector so I can reuse the subroutines in here in the kernel,
; since NASM can't link this like a compiler would and allow me to run these from the bootloader
; This is technically an extension of the bootloader

START:

call TTY_CLEAR

mov [BOOT_DRIVE], Dl

; Clear carry ahead of operation to test after
clc

; Get drive parameters
xor DI, DI
mov ES, DI
mov Ah, 0x08
int 0x13

jc GET_PARAM_ERROR

; Save parameters

; Sectors
and Cl, 0b00111111
; No need to increment, sectors already start at 1
mov [BOOT_DRIVE.SECTORS], Cl
; Cylinders
inc Ch
mov [BOOT_DRIVE.CYLINDERS], Ch
; Heads
inc Dh
mov [BOOT_DRIVE.HEADS], Dh

; Read to next sector in memory
mov BX, 0
mov ES, BX
mov BX, 0x700
; Read boot drive
mov SI, BOOT_DRIVE
; Read whole system size - 1, because this is first system sector
mov AX, DISK_OS_READ
; Read starting from head 0, cylinder 0, sector 3
mov Dh, 0
mov Ch, 0
mov Cl, 3

call READ_SECTORS
jmp OS_START

GET_PARAM_ERROR:
mov SI, .MESSAGE
call TTY_PRINT
jmp $
.MESSAGE: db "Error getting drive parameters", 0

NEWLINE: db 0x0A, 0x0D, 0

BOOT_DRIVE: db 0
.SECTORS: db 0
.CYLINDERS: db 0
.HEADS: db 0

%include "asm/disk_read.asm"

%include "asm/tty.asm"
%include "asm/str.asm"

times 512 - ($-START) db 0

FS_TABLE:
%include "asm/fs_table.asm"

OS_DISK_START:

%include "asm/sysint.asm"
%include "asm/lba_convert.asm"
%include "asm/alloc.asm"
%include "asm/filesys.asm"

OS_START:
; Clear alloc table
;mov AX, MEM_ALLOC_SEGM
;mov ES, AX
;mov DI, MEM_ALLOC_ADDR
;mov CX, MEM_ALLOC_SIZE / 2
;rep stosw

; Getting free memory up to EBDA
clc
int 0x12
jc .MMAP_EBDA_ERROR

sub SP, 5
mov SI, SP
mov BX, 0
mov [SI + 4], Bl
call STR_HEX_WORD
call TTY_PRINT

mov AX, 0x0E0A
int 0x10
mov Al, 0x0D
int 0x10

mov SI, MEM_FREE_START_SEGM
call STR_HEX_WORD
call TTY_PRINT

call INIT_INT_OS

jmp $

.MMAP_EBDA_ERROR:
mov SI, .MMAP_EBDA_ERROR_MSG
call TTY_PRINT
jmp $

.MMAP_EBDA_ERROR_MSG: db "Error getting memory up to EBDA", 0

times ((FS_OS_SIZE - 1) * 512) - ($-OS_DISK_START) db 0