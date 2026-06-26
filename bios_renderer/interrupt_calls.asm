[BITS 32]

EXCEP_PANIC_NOERR_HANDLER:
mov ECX, 200*320
mov EBX, 0xa0000

mov EDX, EAX
mov Dh, Dl
mov Dl, 0

.LOOP:
mov [EBX], Dh
inc EBX
inc DX
loop .LOOP

jmp $

;EXCEP_PANIC_ERR_HANDLER:
;jmp $

EXCEP_RESERVED:
iret
