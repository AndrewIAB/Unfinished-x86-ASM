; Print functions for bootloader

VGA_TTY_ADDR equ 0xB8000
VGA_TTY_WIDTH equ 80
VGA_TTY_HEIGHT equ 25

TTY_CURSOR_ADDR: dd VGA_TTY_ADDR

TTY_CLEAR:
	push EAX
	push EDI
	push ECX
	pushf
	
	mov EAX, 0
	mov EDI, VGA_TTY_ADDR
	; Number of reps
	; Setting two chars at a time (each char is two bytes)
	mov ECX, VGA_TTY_WIDTH * VGA_TTY_HEIGHT / 2
	; Increment upwards
	cld
	; Store words from AX to DI for CX reps
	rep stosd
	
	; Reset cursor
	mov EAX, VGA_TTY_ADDR
	mov [TTY_CURSOR_ADDR], EAX
	
	popf
	pop ECX
	pop EDI
	pop EAX
	ret

; Put character al on screen
TTY_PRINT_CHAR:
	push EAX
	push ECX
	pushf
	
	mov ECX, [TTY_CURSOR_ADDR]
	and EAX, 0xFFFF
	
	; Is visible character?
	cmp al, 0x20
	jge .PUT
	
	cmp al, 0x0A
	je .NEWLINE
	cmp al, 0x0D
	je .NEWLINE
	
	; Don't print if character is unknown
	jmp .END
.NEWLINE:
	; Get cursor cell position
	sub ECX, VGA_TTY_ADDR
	shr ECX, 1
	; Set cursor cell to begining of next line
	push EAX
	push EDX
	push EBX
		mov EBX, VGA_TTY_WIDTH
		; Set EAX to cursor cell position
		mov EAX, ECX	
		; Get line number
		; EAX / VGA_TTY_WIDTH
		mov EDX, 0
		div EBX
		; Next line
		inc EAX
		; Return to per-cell counting
		; EAX * VGA_TTY_WIDTH
		mov EDX, 0
		mul EBX
		; Set updated cursor cell to ECX
		mov ECX, EAX
	pop EBX
	pop EDX
	pop EAX
	
	; Get cursor real address
	shl ECX, 1
	add ECX, VGA_TTY_ADDR
	
	jmp .END
.PUT:
	mov ah, 0x0F
	mov [ECX], AX
	
	inc ECX
	inc ECX
.END:
	cmp ECX, VGA_TTY_ADDR + VGA_TTY_WIDTH * VGA_TTY_HEIGHT * 2
	jl .IN_SCREEN
	
	; Off-Screen
	push ES
	push EDI
	push ESI
	push ECX
		; Move all lines below first up one
		; Set segment
		mov AX, DATA_SEG
		mov ES, AX
		; Move to start
		mov EDI, VGA_TTY_ADDR
		; Move from start plus one line
		mov ESI, VGA_TTY_ADDR + VGA_TTY_WIDTH * 2
		; All but 1 line
		mov ECX, VGA_TTY_WIDTH * (VGA_TTY_HEIGHT - 1)
		
		rep movsw
		
		; Clear last line
		mov EDI, VGA_TTY_ADDR + VGA_TTY_WIDTH * (VGA_TTY_HEIGHT - 1) * 2
		mov ECX, VGA_TTY_WIDTH
		; No character
		mov AX, 0
		
		rep stosw
	pop ECX
	pop ESI
	pop EDI
	pop ES
	
	sub ECX, VGA_TTY_WIDTH * 2

.IN_SCREEN:

	mov [TTY_CURSOR_ADDR], ECX

	popf
	pop ECX
	pop EAX
	ret

; Print data at EBX
TTY_PRINT:
	push EAX
	push EBX
	pushf
.LOOP:
	mov al, [EBX]
	cmp al, 0
	je .END
	
	call TTY_PRINT_CHAR
	
	inc EBX
	jmp .LOOP
.END:	
	popf
	pop EBX
	pop EAX
	ret
