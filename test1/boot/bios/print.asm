; Go to beginning of next line
BIOS_PRINT_NEWLINE:
	push AX
	
	mov Ah, 0Eh
	; Line feed
	mov Al, 0Ah
	int 10h
	; Carriage return
	mov Al, 0Dh
	int 10h
	
	pop AX
	ret

; Print string at [BX]
BIOS_PRINT:
	push BX
	push AX
	
	mov Ah, 0Eh
	
BIOS_PRINT.loop:
	mov Al, [BX]
	
	cmp Al, 0
	jz BIOS_PRINT.end
	
	int 10h
	inc BX
	jmp  BIOS_PRINT.loop
	
BIOS_PRINT.end:
	pop AX
	pop BX
	ret

;%if 0
; Print value at AX
BIOS_HEX_PRINT:
	push AX
		mov Al, Ah
		call BIOS_HEX_PRINT_BYTE
	pop AX
	
	call BIOS_HEX_PRINT_BYTE
	
	ret
;%endif

; Print value at Al
BIOS_HEX_PRINT_BYTE:
	push AX

	mov Ah, 0Eh
	
	call BIOS_HEX_PRINT_BYTE.single
	shl Al, 4
	call BIOS_HEX_PRINT_BYTE.single
	
	pop AX
	ret

BIOS_HEX_PRINT_BYTE.single:
	push AX
	mov Ah, 0Eh
	shr Al, 4
	and Al, 0x0F
	
	cmp Al, 0x0A
	jl BIOS_HEX_PRINT_BYTE.low
BIOS_HEX_PRINT_BYTE.high:
	add Al, 7
BIOS_HEX_PRINT_BYTE.low:
	add Al, 48
	int 10h
	pop AX
	ret
	
	pop AX