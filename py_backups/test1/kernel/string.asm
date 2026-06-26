; Set ECX to length of string at [ESI]
STR_GET_LEN:
	pushf
	push AX
	
	mov ECX, ESI
	
STR_GET_LEN.loop:
	mov Al, [ECX]
	
	cmp Al, 0
	jz STR_GET_LEN.end
	
	inc ECX
	jmp STR_GET_LEN.loop
	
STR_GET_LEN.end:
	sub ECX, ESI
	
	pop AX
	popf
	ret

; Put bin of Al in 8 bytes at EDI
STR_FROM_BIN_BYTE:
	pushf
	push AX
	push BX
	push EDI
	
	mov Bl, 0
	mov Ah, 1 << 7
	
STR_FROM_BIN_BYTE.loop:cmp Ah, 0
	je STR_FROM_BIN_BYTE.end
	test Al, Ah
	jz STR_FROM_BIN_BYTE.zero
	
STR_FROM_BIN_BYTE.one:
	mov Bl, '1'
	jmp STR_FROM_BIN_BYTE.loop_next
STR_FROM_BIN_BYTE.zero:
	mov Bl, '0'
STR_FROM_BIN_BYTE.loop_next:
	mov [EDI], Bl
	inc EDI
	shr Ah, 1
	
	cmp Ah, 0
	je STR_FROM_BIN_BYTE.end
	jmp STR_FROM_BIN_BYTE.loop
	
STR_FROM_BIN_BYTE.end:
	pop EDI
	pop BX
	pop AX
	popf
	ret

; Put hex of EAX in 8 bytes at EDI
STR_FROM_HEX_DWORD:
	pushf
	push EDI
	
	push EAX
		shr EAX, 16
		call STR_FROM_HEX_WORD
	pop EAX
	
	add EDI, 4
	call STR_FROM_HEX_WORD
	
	pop EDI
	popf
	ret

; Put hex of AX in 4 bytes at EDI
STR_FROM_HEX_WORD:
	pushf
	push EDI
	
	push AX
		mov Al, Ah
		call STR_FROM_HEX_BYTE
	pop AX

	add EDI, 2
	call STR_FROM_HEX_BYTE
	
	pop EDI
	popf
	ret

; Put hex of Al in 2 bytes at EDI
STR_FROM_HEX_BYTE:
	pushf
	push EAX
	push EDI
	
	and EAX, 0xff
	
	call STR_FROM_HEX_BYTE.single
	shl Al, 4
	inc EDI
	call STR_FROM_HEX_BYTE.single
	
	pop EDI
	pop EAX
	popf
	ret

STR_FROM_HEX_BYTE.single:
	push AX
	shr Al, 4
	;and Al, 0x0F
	
	cmp Al, 0x09
	jle STR_FROM_HEX_BYTE.low
STR_FROM_HEX_BYTE.high:
	add Al, 7
STR_FROM_HEX_BYTE.low:
	add Al, 48
	mov [EDI], Al
	pop AX
	ret