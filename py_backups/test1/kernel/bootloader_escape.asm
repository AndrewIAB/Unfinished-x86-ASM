; Dl = boot drive
; Kernel sectors
;mov Al, (DISK_END - INIT_32) / 0x200
;mov Dh, 0x0,
;mov 
;call SI

; Dl = BOOT DRIVE

mov SI, 0
mov DS, SI
mov SI, DISK_ADDRESS_PACKET
call BIOS_DISK_READ

mov BX, 3
mov [DISK_ADDRESS_PACKET.sect_read], BX
mov BX, 1
mov [DISK_ADDRESS_PACKET.low_lba], BX
mov BX, 0xffff
mov [DISK_ADDRESS_PACKET.offset], BX
mov BX, 0x0
mov [DISK_ADDRESS_PACKET.segment], BX
call BIOS_DISK_READ

; Entering protected mode

; Clear BIOS interrupts
cli

; Load GDT
lgdt [GDT.descriptor]

; Set Control Register 0 bit 0 (Protected mode enabled)
; Can't set cr0 directly -_-
mov eax, cr0
or eax, 0b1
mov cr0, eax

; Long jump into CODE_SEG
jmp CODE_SEG:INIT_32

; =========================== ;
; === For bios functions ===  ;
; =========================== ;

; Need copy of bios disk read, since the original will be overwritten
%include "boot/bios/disk.asm"
%include "boot/bios/print.asm"

; Make sure it's on a 2 byte alignment
times ($-DISK_START) % 2 db 0
; Preset to read 
DISK_ADDRESS_PACKET:
; Packet size
db 0x10
; Always zero
db 0x0
; Sectors to transfer
.sect_read:
dw (DISK_END - INIT_32) / 0x200
; Transfer buffer offset
.offset:
dw 0x800
; Transfer buffer segment
.segment:
dw 0x0
; Lower 32 bits of starting LBA
.low_lba:
dd 0x5
; Upper 16 bits of starting LBA
; Not sure why this is a dword, but thats the docs so meh
.upr_lba:
dd 0x0