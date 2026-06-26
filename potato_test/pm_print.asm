[BITS 32]

%define TTY_WIDTH 80

; Move EBX to start of next line
PM_PRINT_NEWLINE:
pushf
push EAX
push EDX

mov EDX, 0
mov EAX, EBX
mov EBX, TTY_WIDTH * 2
div EBX
mov EDX, 0
mul EBX

mov EBX, EAX
add EBX, TTY_WIDTH * 2

pop EDX
pop EAX
popf
ret


; Print string at ESI to cursor position EBX and return new cursor position to EBX
PM_PRINT_STRING:
push EAX
push EDX
push ESI
pushf

mov Ah, 0x0f

.LOOP:
mov Al, [ESI]

cmp Al, 0
je .END

cmp Al, 0x0a
je .NEWLINE

mov [EBX + TTY_ADDR], AX
inc ESI
add EBX, 2
jmp .LOOP

.NEWLINE:
call PM_PRINT_NEWLINE
inc ESI
jmp .LOOP

.END:
popf
pop ESI
pop EDX
pop EAX
ret
