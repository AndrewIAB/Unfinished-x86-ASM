; TODO: ADD FAILSAFE SHIT
; TODO: ADD PROPPER TESTS
; TODO: DEVICE CONTROL?
PS2_INIT:
	pushf
	push AX
	
	; Dissable port 1
	mov Al, 0xAD
	out 0x64, Al

	;; Test port 1
	;mov Al, 0xAB
	;out 0x64, Al
	;in Al, 0x60
	;call T_PRINT_HEX_BYTE

	; Enable port 1
	mov Al, 0xAE
	out 0x64, Al

	; Flush output buffer
	LOOP_CLEAR_PORT:
	in Al, 0x60
	cmp Al, 0
	jne LOOP_CLEAR_PORT
	
	pop AX
	popf
	ret