[ORG 0x7C00]

; Copies are monochrome
MBR_COPY:
; Short jump
jmp short .BOOTCODE
.DISKDATA:
; 0x02
;Sector count w/ 2 byte padding at end
dq 0
; 0x0A
; Drive type w/ padding
dw 0
; 0x0C
; Bootloader size
dw 0
; 0x0E
; Sector table size
dd 0xdddddddd
; 0x12
; Root table size
dw 0
.BOOTCODE:
; 0x14

mov BX, BYTESTR
mov SI, 0x7C02 + 7
mov CX, 8
SIZE_LOOP:
mov Al, [SI]
call GET_BYTE_STR
call PRINT_STR
dec SI
loop SIZE_LOOP

jmp $

%include "asm\\bootsect_subroutines.asm"

times (0x200 - 2)-($-MBR_COPY) db 0
dw 0xAA55