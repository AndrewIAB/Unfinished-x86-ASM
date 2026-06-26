[BITS 16]

; Print string at SI
TTY_PRINT:
push AX
push SI
pushf

; Setup Ah for tty put character
mov Ah, 0x0E
.LOOP:
; Test if current character is null terminator
mov Al, [SI]
cmp Al, 0
je .END
; Put character and increment
inc SI
int 0x10
; Continue loop
jmp .LOOP

.END:

popf
pop SI
pop AX
ret