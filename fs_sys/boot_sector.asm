[BITS 16]
[ORG 0x7c00]

BOOTSECTOR:
mov AX, 0
mov SS, AX
mov ES, AX
mov DS, AX
mov FS, AX
mov GS, AX

mov BP, 0x7bff
mov SP, BP

mov [DISK], Dl

; Disk parameters
mov Ah, 0x8
int 0x13

jc ERROR_DISK_PARAMS

mov [DISK.HEADS], Dh

mov Dl, Cl
and Dl, 0b111111
mov [DISK.SECTORS], Cl

mov Dh, Cl
shr Dh, 6
mov Dl, Ch
mov [DISK.CYLINDERS], DX

mov CX, 1
mov BX, 0x7e00
call READ_SECTOR

mov SI, FREESECT_CHECK
mov DI, 0x7e00 + 0x1f8
mov CX, 8
repe cmpsb
jne ERROR_CHECKSUM

mov CX, 2
mov BX, 0x7e00
call READ_SECTOR

mov SI, FILETABLE_CHECK
mov DI, 0x7e00 + 0x1f4
mov CX, 8
rep cmpsb
jne ERROR_CHECKSUM

; Read bootloader file header
mov CX, [0x7e00]
test CX, CX
jz ERROR_CHECKSUM
mov BX, 0x7e00
call READ_SECTOR

mov SI, FILEHEADER_CHECK
mov DI, 0x7e00 + 0x1fc
mov CX, 4
rep cmpsb
;jne ERROR_CHECKSUM

mov DX, [0x7e00 + 64]
mov BX, [0x7e00 + 64 + 7]
mov CX, [0x7e00 + 64 + 2]

READ_LOOP:
test DX, DX
jz END_LOOP

call READ_SECTOR

inc CX
add BX, 512
dec DX
jmp READ_LOOP

END_LOOP:
jmp 0x8000

FREESECT_CHECK:
db "FREESECT"

FILETABLE_CHECK:
db "FTSECTOR"

FILEHEADER_CHECK:
db "DESC"

ERROR_CHECKSUM:
mov BX, .STR
call PRINT_S
jmp $
.STR:
db "CHECKSUM ERR", 0

ERROR_DISK_PARAMS:
mov BX, .STR
call PRINT_S
jmp $
.STR:
db "DISK PARAM ERR", 0

ERROR_DISK_READ:
mov BX, .STR1
call PRINT_S

mov BX, [READ_SECTOR.C]
call PRINT_W
mov BX, .STR2
call PRINT_S

mov Bl, [READ_SECTOR.H]
call PRINT_B
mov BX, .STR2
call PRINT_S

mov Bl, [READ_SECTOR.S]
call PRINT_B
mov BX, .STR3
call PRINT_S

; 0e, '('
mov AX, 0x0e28
int 0x10

mov BX, [DISK.CYLINDERS]
call PRINT_W
mov BX, .STR2
call PRINT_S

mov Bl, [DISK.HEADS]
call PRINT_B
mov BX, .STR2
call PRINT_S

mov Bl, [DISK.SECTORS]
call PRINT_B
mov BX, .STR3
call PRINT_S

jmp $
.STR1:
db "DISK ERROR (", 0
.STR2:
db ",", 0
.STR3:
db")", 0

DISK:
db 0
.CYLINDERS:
dw 0
.HEADS:
db 0
.SECTORS:
db 0

; Read LBA sector CX from boot drive to buffer at ES:BX
READ_SECTOR:
pusha
pushf

push ES
push BX

mov AX, CX

mov BX, [DISK.SECTORS]
mov DX, 0
div BX
mov [READ_SECTOR.S], Dl
mov BX, [DISK.HEADS]
mov DX, 0
div BX
mov [READ_SECTOR.H], Dl

mov AX, 0
mov BX, 0
mov Al, [DISK.SECTORS]
mov Bl, [DISK.HEADS]
mul Bl

mov BX, AX
mov AX, CX
mov DX, 0
div BX
mov [READ_SECTOR.C], AX

mov Al, 1
mov CX, [READ_SECTOR.C]
shl Cl, 6
mov Dl, [READ_SECTOR.S]
inc Dl
and Dl, 0b00111111
or Cl, Dl
mov Dh, [READ_SECTOR.H]
mov Dl, [DISK]

pop BX
pop ES

mov Ah, 0x2
int 0x13

jc ERROR_DISK_READ

popf
popa
ret
.C:
dw 0
.H:
db 0
.S:
db 0

; Print string at BX
PRINT_S:
pusha
pushf

mov Ah, 0xe
.LOOP:
mov Al, [BX]
cmp Al, 0
je .END
int 0x10
inc BX
jmp .LOOP

.END:
popf
popa
ret

; Print byte Bl
PRINT_B:
pusha
pushf

mov Ah, 0xe

mov Al, Bl
shr Al, 4
cmp Al, 9
jg .B1
add Al, '0'
jmp .EB1
.B1:
add Al, 'A' - 10
.EB1:
int 0x10

mov Al, Bl
and Al, 0xf
cmp Al, 9
jg .B2
add Al, '0'
jmp .EB2
.B2:
add Al, 'A' - 10
.EB2:
int 0x10

popf
popa
ret

; Print word BX
PRINT_W:
pusha

mov Al, Bl
mov Bl, Bh
call PRINT_B
mov Bl, Al
call PRINT_B

popa
ret

TIMES 510 - ($-BOOTSECTOR) DB 0
DW 0xaa55
