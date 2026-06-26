[BITS 16]

; Print string at BX
PRINT_STR:
	push AX
	push BX
	pushf
	
	mov ah, 0x0e
	
	.LOOP:
	mov al, [BX]
	cmp al, 0
	je .END
	
	inc BX
	int 0x10
	jmp .LOOP

	.END:
	popf
	pop BX
	pop AX
	ret

; Set BYTESTR using hex of al
GET_BYTE_STR:
	push AX
	push BX
	push CX
	pushf
	
	call GET_HEX_CHAR
	mov ch, [GET_HEX_CHAR.RETURN]

	shr al, 4
	call GET_HEX_CHAR
	mov cl, [GET_HEX_CHAR.RETURN]
	
	mov [BYTESTR], CX
	
	popf
	pop CX
	pop BX
	pop AX
	ret

; Sets GET_HEX_CHAR.RETURN to hex character for lower 4 bits of al
GET_HEX_CHAR:
	push AX
	pushf

	and AX, 0x0f
	cmp al, 9

	jg .BRANCH
		; If al <= 9
		add al, '0'
		jmp .END
	.BRANCH:
		; If al > 9
		add al, 'A' - 10
	
	.END:
	
	mov [.RETURN], al

	popf
	pop AX
	ret
.RETURN: db 0

BYTESTR: times 3 db 0