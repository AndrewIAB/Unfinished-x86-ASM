[BITS 16]

; Get CHS registers for LBA at AX and disk at SI
; Sets Dh, Ch, and Cl
CONVERT_LBA_CHS:
; [BP - 2] : 2 : LBA
; [BP - 4] : 1 : LBA / SPT
; [BP - 5] : 1 : LBA % SPT
; [BP - 6] : 1 : C
; [BP - 7] : 1 : H
; [BP - 8] : 1 : S
push BP
mov BP, SP
sub SP, 8

pushf
push AX
push BX
push DX

mov [BP - 2], AX

xor BX, BX
xor DX, DX
mov Bl, [SI + DRIVE_SECTORS_OFF]
div BX

; LBA / SPT
mov [BP - 4], AX
; LBA % SPT
mov [BP - 5], Dl

xor AX, AX
xor BX, BX
mov Al, [SI + DRIVE_HEADS_OFF]
mov Bl, [SI + DRIVE_SECTORS_OFF]
mul Bl
; HPC * SPT
mov BX, AX

; LBA / (HPC * SPT)
xor DX, DX
mov AX, [BP - 2]
div BX
; AX = C
mov [BP - 6], Al

xor AX, AX
xor BX, BX
xor DX, DX
; LBA / SPT
mov AX, [BP - 4]
mov Bl, [SI + DRIVE_HEADS_OFF]
div BX
; Heads
mov [BP - 7], Dl

xor AX, AX
; LBA % SPT + 1
mov Al, [BP - 5]
inc Al
; S
mov [BP - 8], Al

pop DX
pop BX
pop AX

mov Dh, [BP - 7]
mov Ch, [BP - 6]
mov Cl, [BP - 8]

popf
leave

ret