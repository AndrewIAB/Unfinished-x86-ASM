; Convert hex al to string
HEX_BYTE_TO_STR:
	push EAX
	pushf
	
	; First character (lower 4 bits)
	
	mov ah, al
	and ah, 0x0F
	cmp ah, 9
	jg .BRANCH1
	
	add ah, '0'
	jmp .CHAR1
.BRANCH1:
	add ah, 'A' - 10
.CHAR1:
	mov [.STR + 1], ah
	
	; Second character (upper 4 bits)
	
	mov ah, al
	shr ah, 4
	cmp ah, 9
	jg .BRANCH2
	
	add ah, '0'
	jmp .CHAR2
.BRANCH2:
	add ah, 'A' - 10
.CHAR2:
	mov [.STR], ah
	
	; GTFO
	
	popf
	pop EAX
	ret
.STR: times 3 db 0

; Convert hex AX to string
HEX_WORD_TO_STR:
	push EAX
	push EBX
	pushf
	
	mov EBX, EAX
	
	mov al, bh
	call HEX_BYTE_TO_STR
	
	mov AX, [HEX_BYTE_TO_STR.STR]
	mov [.STR + 0], AX
	
	mov al, bl
	call HEX_BYTE_TO_STR
	
	mov AX, [HEX_BYTE_TO_STR.STR]
	mov [.STR + 2], AX
	
	popf
	pop EBX
	pop EAX
	ret
.STR: times 5 db 0

; Convert hex EAX to string
HEX_DWORD_TO_STR:
	push EAX
	push EBX
	pushf
	
	mov EBX, EAX
	
	shr EAX, 16
	call HEX_WORD_TO_STR
	
	mov EAX, [HEX_WORD_TO_STR.STR]
	mov [.STR + 0], EAX
	
	mov AX, BX
	call HEX_WORD_TO_STR
	
	mov EAX, [HEX_WORD_TO_STR.STR]
	mov [.STR + 4], EAX
	
	popf
	pop EBX
	pop EAX
	ret
.STR: times 9 db 0

; Convert binary al to string
BIN_BYTE_TO_STR:
	push EAX
	push EBX
	pushf
	
	mov EBX, .STR
.LOOP:
	cmp EBX, .STR + 8
	je .END

	test al, 0b10000000
	jnz .PUT_ONE
	
	mov [EBX], '0'
	jmp .AFTER_BRANCH
.PUT_ONE:
	mov [EBX], '1'
.AFTER_BRANCH:
	inc EBX
	shl al, 1
	jmp .LOOP
.END:
	popf
	pop EBX
	pop EAX
	ret
.STR: times 9 db 0