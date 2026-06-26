VGA_DISABLE_CURSOR:
	pushf
	push AX
	push DX
	
	mov DX, 0x3D4
	mov Al, 0x0A
	out DX, Al

	inc DX
	mov Al, 0x20
	out DX, Al
	
	pop AX
	pop DX
	popf
	ret

; Set scanlines with Bl (start) and Bh (end)
VGA_ENABLE_CURSOR:
	pushf
	push AX
	push DX
	
	; Select register 0x0A
	mov Al, 0x0A
	mov DX, 0x3D4
	out DX, Al
	; Set value at register
	inc DX
	in Al, DX
	and Al, 0xC0
	or Al, Bl
	out DX, Al
	
	; Select register 0x0B
	mov Al, 0x0B
	mov DX, 0x3D4
	out DX, Al
	; Set value at register
	inc DX
	in Al, DX
	and Al, 0xE0
	or Al, Bh
	out DX, Al
	
	pop DX
	pop AX
	popf
	ret

; Set offset with BX
VGA_SET_CURSOR_OFF:
	pushf
	push AX
	push DX
	
	; Select VGA register 0x0F
	mov DX, 0x3D4
	mov Al, 0x0F
	out DX, Al
	; Write low byte
	inc DX
	mov Al, Bl
	out DX, Al
	
	; Select VGA register 0x0E
	mov DX, 0x3D4
	mov Al, 0x0E
	out DX, Al
	; Write high byte
	inc DX
	mov Al, Bh
	out DX, Al
	
	pop DX
	pop AX
	popf
	ret

; Output offset to BX
VGA_GET_CURSOR_OFF:
	pushf
	push AX
	push DX
	
	; Select VGA register 0x0F
	mov DX, 0x3D4
	mov Al, 0x0F
	out DX, Al
	; Get low byte
	inc DX
	in Al, DX
	mov Bl, Al
	
	; Select VGA register 0x0E
	mov DX, 0x3D4
	mov Al, 0x0E
	out DX, Al
	; Write high byte
	inc DX
	in Al, DX
	mov Bh, Al
	
	pop DX
	pop AX
	popf
	ret