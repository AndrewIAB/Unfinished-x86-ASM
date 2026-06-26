[BITS 16]

; Print string at SI
BIOS_PRINT_STRING:
pusha

mov Ah, 0x0e

.LOOP:
mov Al, [si]
inc SI

cmp Al, 0x0
je .END

int 0x10
jmp .LOOP

.END:
popa
ret

; Print byte at Bl
BIOS_PRINT_BYTE:
pusha

mov Ah, 0x0e

mov Al, Bl
shr Al, 4
call .PCHAR
int 0x10

mov Al, Bl
call .PCHAR
int 0x10

popa
ret

.PCHAR:
and Al, 0x0f
add Al, '0'

cmp Al, '9'
jle .PCHAR_BRANCH

add Al, 'A' - '9' - 1
.PCHAR_BRANCH:
ret

; Print byte at BX
BIOS_PRINT_WORD:
pusha

mov AX, BX
mov Bl, Ah
call BIOS_PRINT_BYTE
mov Bl, Al
call BIOS_PRINT_BYTE

popa
ret

; Read Al sectors from disk Dl to address ES:BX
; Start reading from sector 2
; Return sectors read to Al and return code to Ah
BIOS_READ_SECTORS_SMALL:
pusha

mov Ah, 0x02
mov Ch, 0x00
mov Cl, 0x02
mov Dh, 0x00

int 0x13

mov [.CODE], AX
popa
mov AX, [.CODE]
ret
.CODE:
dw 0
