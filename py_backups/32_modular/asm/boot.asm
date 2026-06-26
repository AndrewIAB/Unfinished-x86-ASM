[ORG 0x7C00]
[BITS 16]

mov AX, 0
mov SS, AX
mov DS, AX
mov ES, AX

mov SP, 0x7c00 - 2
mov BP, SP



jmp $

times 510 - ($ - $$) db 0
dw 0xAA55