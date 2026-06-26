[BITS 16]
; Generally would be 0x7C00, but the first 0x38 bytes are taken by the filesystem data
[ORG 0x7C38]

RESERVED_SECTORS equ 0x7C04

; Reset segments
mov AX, 0
mov DS, AX
mov ES, AX
mov FS, AX
mov GS, AX
mov SS, AX

; Set stack
mov SP, 0x7C00 - 1
mov BP, SP

; Check if loaded on the first hard drive in the system
; Doing this so I don't have to write a USB/Floppy driver just to access the system in the bootloader
cmp dl, 0x80
je GOOD_DRIVE_NUMBER
; Bad drive num
mov BX, DRIVE_NUM_BAD_STR
call PRINT_STR
jmp $

GOOD_DRIVE_NUMBER:

; Only using lower 8 bits of reserved sectors
mov al, [RESERVED_SECTORS]
cmp al, 1
jg FAT_GOOD

; FAT bad
; Either reserved is 0, indicating the bootsector is improperly setup
; Or reserved is 1, meaning there are no bootloader sectors
mov BX, FAT_BAD_STR
call PRINT_STR
jmp $

FAT_GOOD:

; Don't include current sector
dec al

; Print number of sectors to read
call GET_BYTE_STR
mov BX, BYTESTR
call PRINT_STR

; Read sectors in CHS
mov ah, 0x02
; Cylinder offset
mov ch, 0
; Sector offset
; Start at 2 to read after bootsect
mov cl, 2
; Head offset
mov dh, 0
; First hard drive (should be current drive)
mov dl, 0x80
; Read to 0x7E00
mov BX, 0
mov ES, BX
mov BX, 0x7E00

int 0x13

; Test if the read succeeded
jnc READ_GOOD

; Error code = ah

mov al, ah
call GET_BYTE_STR

mov ah, 0x0E
mov al, 0xA ; LINE FEED
int 0x10
mov al, 0xD ; CARRIAGE RETURN
int 0x10

mov BX, READ_BAD_STR
call PRINT_STR

mov BX, BYTESTR
call PRINT_STR

mov al, ')'
int 0x10

jmp $

READ_GOOD:

; Load memory map

; Clear number of data structures @ 0x500
mov EAX, 0
mov [0x500], EAX
mov [0x504], EAX

; EBX must be set to 0 for first call
mov EBX, 0
; Load to roughly beginning of conventional memory at 0x508
; IE end of temporary stack
; 0x500-0x507 is used to store the number of smap data structures (though it'll only be stored as a double word, the additionaly bytes are just for alignment)
mov DI, 0
mov ES, DI
mov DI, 0x508
; Maximum data to fill
mov ECX, 24

SMAP_LOOP:
mov EAX, 0xE820
; "SMAP", the system map signiture
mov EDX, 0x534D4150
int 0x15
; Carry set on failure
jc SMAP_END

mov EAX, [0x500]
inc EAX
mov [0x500], EAX

; ECX set to buffer size returned
; If the buffer size is 24, it's an ACIP 3.0 buffer. Otherwise it should be 20 bytes
cmp ECX, 24
je SMAP_BRANCH

; Still set last 4 bytes to 1 if not a 24-byte buffer for compatability or something
mov EAX, 1
mov [DI + 20], EAX

SMAP_BRANCH:

; Next structure address
add DI, 24

; EBX set to 0 when done reading
cmp EBX, 0
jne SMAP_LOOP

SMAP_END:

; Disable cursor
mov ah, 0x01
mov ch, 0b00100000
int 0x10

; Switch to protected mode

; Clear interrupts
cli
; Load GDT to GDT Register
lgdt [GDT.DESCRIPTOR]
; Set protected mode bit
mov EAX, CR0
or EAX, 1
mov CR0, EAX

; Jump to loaded 32-bit bootloader in code segment
jmp 8:0x7E00


; Inline data / subroutines


DRIVE_NUM_BAD_STR: db "Must run on HDD1", 0
READ_BAD_STR: db "Bad read (", 0
FAT_BAD_STR: db "Bad reserved sect", 0

%include "asm\\bootsect_subroutines.asm"

GDT:
; (0)
; Null segment
dq 0
; (8)
; Code segment
dw 0xffff ; Limit (0-15)
dw 0x0000 ; Base (0-15)
db 0x00 ; Base (16-32)
db 0b10011011 ; Access byte
db 0b11001111 ; Flags | Limit (16-19)
db 0x00 ; Base (24-31)
; (16)
; Data segment
dw 0xffff ; Limit (0-15)
dw 0x0000 ; Base (0-15)
db 0x00 ; Base (16-32)
db 0b10010011 ; Access byte
db 0b11001111 ; Flags | Limit (16-19)
db 0x00 ; Base (24-31)

.DESCRIPTOR:
dw 23 ; Size of GDT minus one
dd GDT ; Offset to GDT

; Pad to 448 bytes
times 454 - ($ - $$) db 0