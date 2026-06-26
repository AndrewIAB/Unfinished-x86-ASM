[ORG 0x7c00]
[BITS 16]

%include "pm_segments.asm"
%define MAIN_SECTORS ((END_MAIN-START_MAIN)/512)

START_BOOT:

xor AX, AX
mov SS, AX
mov DS, AX
mov ES, AX
mov FS, AX
mov GS, AX

; LBA read
; Dl is set to the boot drive by bios
mov SI, DISK_ACCESS_PACKET
mov Ah, 0x42
int 0x13

jc ERROR

; Delay
mov CX, 0xf
mov DX, 0x4240
mov Ah, 0x86
int 0x15

; Set video mode
mov Ah, 0
mov Al, 0x13
int 0x10

cli

lgdt [GDT.DESCRIPTOR]

mov EAX, CR0
or EAX, 1
mov CR0, EAX

jmp CODE_SEG:0x7e00

ERROR:
mov Ah, 0x0e
mov Al, 'E'
int 0x10
mov Al, 'R'
int 0x10
mov Al, 'R'
int 0x10
mov Al, 'O'
int 0x10
mov Al, 'R'
int 0x10
jmp $

; Needs to be on 8 byte alignment
TIMES (($-START_BOOT+7)/8)*8 - ($-START_BOOT) DB 0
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
dw GDT.DESCRIPTOR-GDT-1
dd GDT

; Needs to be on 4 byte alignment
TIMES (($-START_BOOT+3)/4)*4 - ($-START_BOOT) DB 0
DISK_ACCESS_PACKET:
db 16 ; Size of packet
db 0
dw MAIN_SECTORS ; Number of sectors
dw 0x7e00 ; Buffer Address
dw 0      ; Buffer Segment
dd 1 ; Lower 32 bits of LBA offset
dw 0 ; Upper 16 bits of LBA offset
dw 0

TIMES 510-($-START_BOOT) DB 0
dw 0xaa55

START_MAIN:
incbin "bin/start"
END_MAIN:

