[org 7C00h]
[bits 16]

%define NEWLINE_BYTES 0Ah, 0Dh

START:

; Reset segments
; Can't set directly, so set with AX
mov AX, 0
mov SS, AX
mov CS, AX
mov DS, AX
mov ES, AX
mov FS, AX
mov GS, AX

; Dl is set to boot drive index by BIOS
mov [BOOT_DRIVE], Dl

; Get stack out of the way for later disk reads
mov SP, 0xFFFF
mov SS, SP
mov SP, 0xFFFE
mov BP, SP

; Set VGA video mode to 3h
mov Ah, 0h
mov Al, 3h
int 10h

;mov BX, STR_BOOT
;call BIOS_PRINT

;mov Dl, [BOOT_DRIVE]
;mov SI, 0
;mov DS, SI
;mov SI, DISK_ADDRESS_PACKET
;call BIOS_DISK_READ

mov EBX, 0x00000000

LOOP_SMAP:
mov EAX, 0x0000E820
mov EDX, 0x534D4150 ; 'SMAP'
mov ECX, 0x00000018
mov DI, 0
mov ES, DI
mov DI, 0x7E00
int 0x15

jc END_SMAP
;test EBX, EBX
;jz END_SMAP

mov AX, [0x7E00 + 0x6]
call BIOS_HEX_PRINT
mov AX, [0x7E00 + 0x4]
call BIOS_HEX_PRINT
mov AX, [0x7E00 + 0x2]
call BIOS_HEX_PRINT
mov AX, [0x7E00 + 0x0]
call BIOS_HEX_PRINT

mov BX, STR_DASH
call BIOS_PRINT

mov AX, [0x7E00 + 0xE]
call BIOS_HEX_PRINT
mov AX, [0x7E00 + 0xC]
call BIOS_HEX_PRINT
mov AX, [0x7E00 + 0xA]
call BIOS_HEX_PRINT
mov AX, [0x7E00 + 0x8]
call BIOS_HEX_PRINT

mov BX, STR_COLON
call BIOS_PRINT

mov AX, [0x7E00 + 0x10]
call BIOS_HEX_PRINT

call BIOS_PRINT_NEWLINE

jmp LOOP_SMAP

END_SMAP:

call BIOS_PRINT_NEWLINE

mov EAX, EBX
shr EAX, 16
call BIOS_HEX_PRINT

mov AX, BX
call BIOS_HEX_PRINT

;mov Al, Ah
;call BIOS_HEX_PRINT_BYTE

;mov EAX, EBX
;shr EAX, 16
;call BIOS_HEX_PRINT
;mov AX, BX
;call BIOS_HEX_PRINT
;
;call BIOS_PRINT_NEWLINE

jmp $

;; Jump into escape
;mov Dl, [BOOT_DRIVE]
;jmp 0x0:0x600

; Set from Dl on boot
BOOT_DRIVE: db 0
;STR_BOOT: db "HAIII HIIH HAIIHHHHHH !!!!!!!11!!1!", NEWLINE_BYTES, 0

STR_DASH: db " - ", 0
STR_COLON: db " : ", 0

; Make sure it's on a 2 byte alignment
times ($-START) % 2 db 0
; Preset to read 
DISK_ADDRESS_PACKET:
; Packet size
db 0x10
; Always zero
db 0x0
; Sectors to transfer
dw 0x1
; Transfer buffer offset
dw 0x600
; Transfer buffer segment
dw 0x0
; Lower 32 bits of starting LBA
dd 0x4
; Upper 16 bits of starting LBA
; Not sure why this is a dword
dd 0x0

;%include "boot/gdt_descriptor.asm"

%include "boot/bios/print.asm"
%include "boot/bios/disk.asm"

times 510-($-START) db 0
dw 0xAA55

KERNEL_DISK_START:
incbin "kernel.bin"
KERNEL_DISK_END: