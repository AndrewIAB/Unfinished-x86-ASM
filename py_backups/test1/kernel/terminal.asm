BACKSPACE_BYTE	equ 0x08
TAB_BYTE 		equ	0x09
NEWLINE_BYTE	equ	0x0A

TTY_LINE_LENGTH	equ 80
TTY_LINE_SIZE	equ (TTY_LINE_LENGTH * 2)
TTY_LINE_DWORDS	equ (TTY_LINE_SIZE / 4)
TTY_NUM_LINES	equ 25

TTY_PAGE_LENGTH	equ TTY_LINE_LENGTH * TTY_NUM_LINES
TTY_PAGE_SIZE	equ TTY_PAGE_LENGTH * 2
TTY_PAGE_DWORDS	equ TTY_PAGE_SIZE / 4

VGA_ADDR		equ 0xB8000
VGA_ADDR_END	equ VGA_ADDR + TTY_PAGE_SIZE - 1

%macro m_UPDATE_CURSOR 0
	push BX
	
	mov BX, [OS_CURSOR]
	call VGA_SET_CURSOR_OFF
	
	pop BX
%endmacro

%macro m_SET_CURSOR_BX 0
	mov [OS_CURSOR], BX
	call VGA_SET_CURSOR_OFF
	
%endmacro

%macro m_SET_CURSOR 1
	push BX

	mov BX, %1
	m_SET_CURSOR_BX
	
	pop BX
%endmacro

; Set %3 dwords to %2 at %1
; %1 = DST
; EAX = %2
; ECX = %3
%macro m_MEMSET_DWORD 3
	push EAX
	push ECX
	push EDI
	
	mov EDI, %1
	mov EAX, %2
	mov ECX, %3
	
	rep stosd
	
	pop EDI
	pop ECX
	pop EAX
%endmacro

; Set visual cursor to [OS_CURSOR]
T_UPDATE_CURSOR:
	m_UPDATE_CURSOR
	ret
; Set [OS_CURSOR] and visual cursor to BX
T_SET_CURSOR:
	m_SET_CURSOR_BX
	ret

; Print string at ESI
T_PRINT_STR:
	pushf
	push AX
	push ESI

T_PRINT_STR.loop:
	mov Al, [ESI]

	cmp Al, 0
	je T_PRINT_STR.end
	
	call T_PUT_CHAR
	
	inc ESI
	
	jmp T_PRINT_STR.loop

T_PRINT_STR.end:
	pop ESI
	pop AX
	popf
	ret

; Set AX to the number of characters between the current cursor position and the next newline
T_GET_NEXT_NEWLINE:
	ret

; Print number at Al as binary
T_PRINT_BIN_BYTE:
	pushf
	push ESI
	push EDI

	push EBP
	mov EBP, ESP
	sub ESP, 9
	
	push EAX
	mov EAX, 0x0
	mov [EBP-4], EAX
	mov [EBP-8], EAX
	mov [EBP-9], Al
	pop EAX
	
	mov EDI, ESP
	call STR_FROM_BIN_BYTE
	
	mov ESI, EDI
	call T_PRINT_STR
	
	mov ESP, EBP
	pop EBP
	
	pop EDI
	pop ESI
	popf
	ret

; Print number at EAX
T_PRINT_HEX_DWORD:
	pushf
	push ESI
	push EDI

	push EBP
	mov EBP, ESP
	sub ESP, 0x9

	push EAX
	mov EAX, 0x0
	mov [EBP-4], EAX
	mov [EBP-8], EAX
	mov [EBP-9], Al
	pop EAX
	
	mov EDI, ESP
	call STR_FROM_HEX_DWORD
	
	mov ESI, EDI
	call T_PRINT_STR

	mov ESP, EBP
	pop EBP

	pop EDI
	pop ESI
	popf
	ret

; Print number at AX
T_PRINT_HEX_WORD:
	pushf
	push ESI
	push EDI

	push EBP
	mov EBP, ESP
	sub ESP, 0x5

	push EAX
	mov EAX, 0x0
	mov [EBP-4], EAX
	mov [EBP-5], Al
	pop EAX
	
	mov EDI, ESP
	call STR_FROM_HEX_WORD
	
	mov ESI, EDI
	call T_PRINT_STR

	mov ESP, EBP
	pop EBP

	pop EDI
	pop ESI
	popf
	ret

; Print value at Al
T_PRINT_HEX_BYTE:
	pushf
	push ESI
	push EDI

	push EBP
	mov EBP, ESP
	sub ESP, 0x3

	push EAX
	mov AX, 0x0
	mov [EBP-2], AX
	mov [EBP-3], Al
	pop EAX
	
	mov EDI, ESP
	call STR_FROM_HEX_BYTE
	
	mov ESI, EDI
	call T_PRINT_STR

	mov ESP, EBP
	pop EBP

	pop EDI
	pop ESI
	popf
	ret

%if 1
; Print character at Al to cursor and increment/decrement cursor
T_PUT_CHAR:
	pushf
	push AX
	push BX
	
	mov Ah, [OS_CURSOR_COLOR]
	mov BX, [OS_CURSOR]
	
	; Special characters
	cmp AL, BACKSPACE_BYTE
	je T_PUT_CHAR.backspace
	cmp Al, TAB_BYTE
	je T_PUT_CHAR.tab
	cmp Al, NEWLINE_BYTE
	je T_PUT_CHAR.newline

T_PUT_CHAR.print:
	push EBX
	
	and EBX, 0xffff
	
	; EBX * 2 + VGA_ADDR
	; CURSOR * 2 + VGA_ADDR
	shl EBX, 1
	add EBX, VGA_ADDR
	
	mov [EBX], AX
	
	pop EBX
	
	inc BX
	
	jmp T_PUT_CHAR.end
T_PUT_CHAR.backspace:
	; Get length until next 0x0
	; Copy characters back one
	; Set character at end to 0x0
	; Decrement cursor
	
	push CX
	push EBX

	; CURSOR * 2 + VGA_ADDR
	shl EBX, 1
	add EBX, VGA_ADDR
	
	mov Al, [EBX]
	
	pop EBX
	
	pop CX
	
	dec BX
	
	jmp T_PUT_CHAR.end
T_PUT_CHAR.tab:
	push ECX
	
	; Store character data and cursor
	push AX
	push BX
	
	push DX
	
	mov DX, 0
	mov AX, BX
	mov Bh, 0
	mov Bl, [OS_TERMINAL_TAB_SIZE]
	
	; TAB_WIDTH - CURSOR % TAB_WIDTH
	div BX
	mov AX, BX
	sub AX, DX
	
	pop DX


	; CX = CHARACTERS TO NEXT TAB * 2
	mov ECX, 0
	mov CX, AX
	shl CX, 1
	
	; Restore cursor and character data
	pop BX
	pop AX
	
	; Set character to space
	mov Al, ' '

	push EDI

	; Set output address
	mov DI, BX
	and EDI, 0xffff
	; EDI * 2 + VGA_ADDR
	shl EDI, 1
	add EDI, VGA_ADDR
	
	; Update cursor
	shr CX, 1
	add BX, CX
	
	; Write AX to EDI for ECX bytes
	rep stosw
	
	pop EDI
	
	pop ECX
	jmp T_PUT_CHAR.end
T_PUT_CHAR.newline:
	push AX
	push DX
	
	mov DX, 0
	mov AX, BX
	mov BX, TTY_LINE_LENGTH
	
	; (AX / BX + 1) * BX
	; (CURSOR / WIDTH + 1) * WIDTH
	div BX
	inc AX
	mul BX
	
	mov BX, AX
	
	pop DX
	pop AX
T_PUT_CHAR.end:
	call VGA_SET_CURSOR_OFF
	mov [OS_CURSOR], BX

	pop BX
	pop AX
	popf
	ret
%endif

; Set CX to length of line at cursor
T_GET_LINE_LEN:
	pushf
	push AX
	push ECX

	mov ECX, 0
	mov CX, [OS_CURSOR]
	shl ECX, 1
	add ECX, VGA_ADDR
	
T_GET_LINE_LEN.loop:
	mov AX, [ECX]
	cmp Al, 0x0
	je T_GET_LINE_LEN.end
	
	add ECX, 2
	jmp T_GET_LINE_LEN.loop
	
T_GET_LINE_LEN.end:
	sub ECX, VGA_ADDR
	shr ECX, 1
	mov AX, [OS_CURSOR]
	sub CX, AX
	
	mov AX, CX
	pop ECX
	mov CX, AX
	
	pop AX
	popf
	ret

; Update terminal for certain scancodes at AX
T_SCAN_UPDATE:
	pushf
	
	cmp AX, KEYBOARD_L_ARROW_SCANCODE
	je T_SCAN_UPDATE.L_ARROW
	
	cmp AX, KEYBOARD_U_ARROW_SCANCODE
	je T_SCAN_UPDATE.U_ARROW
	
	cmp AX, KEYBOARD_D_ARROW_SCANCODE
	je T_SCAN_UPDATE.D_ARROW
	
	cmp AX, KEYBOARD_R_ARROW_SCANCODE
	je T_SCAN_UPDATE.R_ARROW
	
	jmp T_SCAN_UPDATE.end
	
T_SCAN_UPDATE.L_ARROW:
	push BX
	mov BX, [OS_CURSOR]
	sub BX, 1
	m_SET_CURSOR_BX
	pop BX
	jmp T_SCAN_UPDATE.end
	
T_SCAN_UPDATE.U_ARROW:
	push BX
	mov BX, [OS_CURSOR]
	sub BX, TTY_LINE_LENGTH
	m_SET_CURSOR_BX
	pop BX
	jmp T_SCAN_UPDATE.end
	
T_SCAN_UPDATE.D_ARROW:
	push BX
	mov BX, [OS_CURSOR]
	add BX, TTY_LINE_LENGTH
	m_SET_CURSOR_BX
	pop BX
	jmp T_SCAN_UPDATE.end
	
T_SCAN_UPDATE.R_ARROW:
	push BX
	mov BX, [OS_CURSOR]
	add BX, 1
	m_SET_CURSOR_BX
	pop BX
	jmp T_SCAN_UPDATE.end
	
T_SCAN_UPDATE.end:
	popf
	ret

; Clear terminal
T_CLEAR:
	pushf
	push EAX
	push ECX
	push EDI

	; Set direction flag to increment
	cld
	m_MEMSET_DWORD VGA_ADDR, 0x0f000f00, TTY_LINE_DWORDS * TTY_NUM_LINES
	
	m_SET_CURSOR 0
	
	pop EDI
	pop ECX
	pop EAX
	popf
	
	ret