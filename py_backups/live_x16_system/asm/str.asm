[BITS 16]

; Write ascii value of hex of Al to [SI] if Al is 0-15
STR_HEX_HALF:
pusha

; Test if >= 10
cmp Al, 10
jge .GREATER

; If 0-9
add Al, '0'
jmp .END

.GREATER:
; If 10-15
add Al, 'A' - 10

.END:
mov [SI], Al

popa
ret

; Write ascii value of hex of Al to [SI]
STR_HEX_BYTE:
pusha

mov Ah, Al
shr Al, 4
call STR_HEX_HALF
mov Al, Ah
and Al, 0x0F
inc SI
call STR_HEX_HALF

popa
ret

; Write ascii value of AX to [SI]
STR_HEX_WORD:
pusha

push AX
mov Al, Ah
call STR_HEX_BYTE
pop AX
add SI, 2
call STR_HEX_BYTE

popa
ret