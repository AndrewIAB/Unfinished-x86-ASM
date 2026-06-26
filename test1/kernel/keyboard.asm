KEYBOARD_BUFFER_POINTER: dd KEYBOARD_BUFFER_BASE
; BIT 0 -> EXTENDED BYTE RECIEVED
; BIT 1 -> L-CTRL HELD
; BIT 2 -> R-CTRL HELD
; BIT 3 -> L-SHIFT HELD
; BIT 4 -> R-SHIFT HELD
; BIT 5 -> CAPS LOCK SET
; === TODO === ;
KEYBOARD_STATE: db 0x0

KEYBOARD_EXTENDED_SHIFT		equ 0
KEYBOARD_CTRL_SHIFT			equ 1
KEYBOARD_SHIFT_SHIFT		equ 2
KEYBOARD_CAPSLOCK_SHIFT		equ 3

KEYBOARD_EXTENDED_BIT		equ 1 << KEYBOARD_EXTENDED_SHIFT
KEYBOARD_CTRL_BIT			equ 1 << KEYBOARD_CTRL_SHIFT
KEYBOARD_SHIFT_BIT			equ 1 << KEYBOARD_SHIFT_SHIFT
KEYBOARD_CAPSLOCK_BIT		equ 1 << KEYBOARD_CAPSLOCK_SHIFT

KEYBOARD_LCTRL_SCANCODE		equ 0x001D
KEYBOARD_RCTRL_SCANCODE		equ 0xE01D
KEYBOARD_LSHIFT_SCANCODE	equ 0x002A
KEYBOARD_RSHIFT_SCANCODE	equ 0x0036
KEYBOARD_CAPSLOCK_SCANCODE	equ 0x003A

KEYBOARD_L_ARROW_SCANCODE	equ 0xE04B
KEYBOARD_U_ARROW_SCANCODE	equ 0xE048
KEYBOARD_D_ARROW_SCANCODE	equ 0xE050
KEYBOARD_R_ARROW_SCANCODE	equ 0xE04D

KEYBOARD_CLEAR_BUFFER:
	push EAX
	
	mov EAX, KEYBOARD_BUFFER_BASE
	mov [KEYBOARD_BUFFER_POINTER], EAX
	
	pop EAX
	ret

; Push Al to keyboard buffer
KEYBOARD_PUSH:
	pushf
	push EDI
	
	mov EDI, [KEYBOARD_BUFFER_POINTER]
	
	cmp EDI, KEYBOARD_BUFFER_HEAD
	jge KEYBOARD_PUSH.end
	
	mov [EDI], Al
	inc EDI
	
	mov [KEYBOARD_BUFFER_POINTER], EDI
	
KEYBOARD_PUSH.end:
	pop EDI
	popf
	ret

; Pop byte from keyboard buffer to Al
KEYBOARD_POP:
	pushf
	push EBX
	
	; Default/fallback
	mov Al, 0
	
	mov EBX, [KEYBOARD_BUFFER_POINTER]
	
	cmp EBX, KEYBOARD_BUFFER_BASE
	jle KEYBOARD_POP.end
	
	dec EBX
	mov Al, [EBX]
	
	mov [KEYBOARD_BUFFER_POINTER], EBX
	
KEYBOARD_POP.end:
	pop EBX
	popf
	ret

KEYBOARD_GET_SCAN:
	pushf
	
	mov Ah, 0
	call KEYBOARD_POP
	
	; If 0
	cmp Al, 0x0
	je KEYBOARD_GET_SCAN.end
	; If not extended
	cmp Al, 0xE0
	jne KEYBOARD_GET_SCAN.end
	
	mov Ah, 0xE0
	call KEYBOARD_POP
	
KEYBOARD_GET_SCAN.end:
	popf
	ret

KEYBOARD_SET_STATE:
	pushf
	push AX
	push BX
	push CX
	
	; Get state
	mov Bh, [KEYBOARD_STATE]
	
	cmp AX, 0
	je KEYBOARD_SET_STATE.end

	; Store AX in CX
	mov CX, AX
	
	; Remove pressed bit
	; AX = Plain scancode
	and Al, 0b01111111
	
	; L-CTRL
	cmp AX, KEYBOARD_LCTRL_SCANCODE
	je KEYBOARD_SET_STATE.LCTRL_SET
	; R-CTRL
	cmp AX, KEYBOARD_RCTRL_SCANCODE
	je KEYBOARD_SET_STATE.RCTRL_SET
	; L-SHIFT
	cmp AX, KEYBOARD_LSHIFT_SCANCODE
	je KEYBOARD_SET_STATE.LSHIFT_SET
	; R-SHIFT
	cmp AX, KEYBOARD_RSHIFT_SCANCODE
	je KEYBOARD_SET_STATE.RSHIFT_SET
	; CAPSLOCK
	cmp AX, KEYBOARD_CAPSLOCK_SCANCODE
	je KEYBOARD_SET_STATE.CAPSLOCK_SET
	
	jmp KEYBOARD_SET_STATE.end
	
KEYBOARD_SET_STATE.LCTRL_SET:
KEYBOARD_SET_STATE.RCTRL_SET:
	mov Bl, KEYBOARD_CTRL_BIT
	jmp KEYBOARD_SET_STATE.key
KEYBOARD_SET_STATE.LSHIFT_SET:
KEYBOARD_SET_STATE.RSHIFT_SET:
	mov Bl, KEYBOARD_SHIFT_BIT
	jmp KEYBOARD_SET_STATE.key
KEYBOARD_SET_STATE.CAPSLOCK_SET:
	mov Bl, KEYBOARD_CAPSLOCK_BIT
	jmp KEYBOARD_SET_STATE.lock
	
KEYBOARD_SET_STATE.key:
	test Cl, 0b10000000
	jz KEYBOARD_SET_STATE.set
	jmp KEYBOARD_SET_STATE.clear

KEYBOARD_SET_STATE.lock:
	test Cl, 0b10000000
	jnz KEYBOARD_SET_STATE.end
	xor Bh, Bl
	jmp KEYBOARD_SET_STATE.end
	
KEYBOARD_SET_STATE.set:
	or Bh, Bl
	jmp KEYBOARD_SET_STATE.end
KEYBOARD_SET_STATE.clear:
	not Bl
	and Bh, Bl
	
KEYBOARD_SET_STATE.end:
	; Set state
	mov [KEYBOARD_STATE], Bh

	pop CX
	pop BX
	pop AX
	popf
	ret

%if 0
; Pop scancode from keyboard buffer
; Ah will equal 0xE0 if recieved code is an extended scancode, otherwise Ah will be cleared
KEYBOARD_GET_SCAN:
	pushf
	push BX
	push CX

	; Default/fallback value
	mov Ah, 0

	call KEYBOARD_POP
	
	cmp Al, 0x0
	je KEYBOARD_GET_SCAN.end
	
	cmp Al, 0xE0
	;je KEYBOARD_GET_SCAN.end
	jne KEYBOARD_GET_SCAN.not_extended
	
	; Is extended
	; Store byte in Ah
	mov Ah, Al
	; Get next byte
	call KEYBOARD_POP
	
KEYBOARD_GET_SCAN.not_extended:
	; Get pressed bit
	mov Cl, Al
	and Cl, 0b10000000
	not Cl
	; Shift to bit 0
	shr Cl, 7

	; Remove pressed bit
	; Plain scancode
	mov BX, AX
	and Bl, 0b01111111
	
	cmp BX, KEYBOARD_LCTRL_SCANCODE
	je KEYBOARD_GET_SCAN.LCTRL_SET
	
	cmp BX, KEYBOARD_RCTRL_SCANCODE
	je KEYBOARD_GET_SCAN.RCTRL_SET
	
	cmp BX, KEYBOARD_LSHIFT_SCANCODE
	je KEYBOARD_GET_SCAN.LSHIFT_SET
	
	cmp BX, KEYBOARD_RSHIFT_SCANCODE
	je KEYBOARD_GET_SCAN.RSHIFT_SET
	
	cmp BX, KEYBOARD_CAPSLOCK_SCANCODE
	je KEYBOARD_GET_SCAN.CAPSLOCK_TOGGLE
	
	jmp KEYBOARD_GET_SCAN.end
	
KEYBOARD_GET_SCAN.LCTRL_SET:
	mov Bl, Cl
	shl Bl, KEYBOARD_LCTRL_SHIFT
	jmp KEYBOARD_GET_SCAN.set_state

KEYBOARD_GET_SCAN.RCTRL_SET:
	mov Bl, Cl
	shl Bl, KEYBOARD_RCTRL_SHIFT
	jmp KEYBOARD_GET_SCAN.set_state
	
KEYBOARD_GET_SCAN.LSHIFT_SET:
	mov Bl, Cl
	shl Bl, KEYBOARD_LSHIFT_SHIFT
	jmp KEYBOARD_GET_SCAN.set_state
	
KEYBOARD_GET_SCAN.RSHIFT_SET:
	mov Bl, Cl
	shl Bl, KEYBOARD_RSHIFT_SHIFT
	jmp KEYBOARD_GET_SCAN.set_state
	
KEYBOARD_GET_SCAN.CAPSLOCK_TOGGLE:
	; Check if capslock is on
	mov Ch, [KEYBOARD_STATE]
	shr Ch, KEYBOARD_CAPSLOCK_SHIFT
	and Ch, 0b00000001
	xor Cl, Ch

	mov Bl, Cl
	shl Bl, KEYBOARD_CAPSLOCK_SHIFT
	jmp KEYBOARD_GET_SCAN.set_state
	
KEYBOARD_GET_SCAN.set_state:
	; Get KEYBOARD_STATE
	mov Bh, [KEYBOARD_STATE]
	; Inverse mask
	not Bl
	and Bh, Bl
	
	; Restore Bl
	not Bl
	; Set bit
	or Bh, Bl
	
	; Set KEYBOARD_STATE
	mov [KEYBOARD_STATE], Bh
	
KEYBOARD_GET_SCAN.end:
	pop CX
	pop BX
	popf
	ret
%endif

; Set Al to ascii code from scancode AX
KEYBOARD_TO_ASCII:
	push BX
	push EAX
	
	and EAX, 0xffff
	mov BX, 0

	; Test if extended scancode
	; TODO: IMPLEMENT CERTAIN EXTENDED SCANCODE CHARACTERS ;3
	cmp Ah, 0xE0
	je KEYBOARD_TO_ASCII.end
	; Test if pressed bit
	test Al, 0b10000000
	jnz KEYBOARD_TO_ASCII.end

	; Get base character
	mov Bl, [EAX + ASCII_SCANCODES]
	; Get keyboard state
	mov Ah, [KEYBOARD_STATE]
	
	; Don't bother if base character = 0
	cmp Bl, 0x0
	je KEYBOARD_TO_ASCII.end
	; Command codes
	cmp Bl, 0x1F
	jle KEYBOARD_TO_ASCII.end
	
; ================================================================================================================== ;
; = Would check for extended ASCII, but if theres any extended ASCII in Bl then something has gone seriously wrong = ;
; ================================================================================================================== ;
	
	; Check if letter or number/symbol
	cmp Bl, 0x61
	jl KEYBOARD_TO_ASCII.symbol
	cmp Bl, 0x7A
	jg KEYBOARD_TO_ASCII.symbol
	
KEYBOARD_TO_ASCII.not_symbol:
	; Only need to check these
	and Ah, KEYBOARD_SHIFT_BIT | KEYBOARD_CAPSLOCK_BIT
	
	; If both active
	cmp Ah, KEYBOARD_SHIFT_BIT | KEYBOARD_CAPSLOCK_BIT
	je KEYBOARD_TO_ASCII.end
	
	; If neither active
	cmp Ah, 0x0
	je KEYBOARD_TO_ASCII.end
	
	jmp KEYBOARD_TO_ASCII.inverse

KEYBOARD_TO_ASCII.symbol:
	; If shift not held
	test Ah, KEYBOARD_SHIFT_BIT
	jz KEYBOARD_TO_ASCII.end
	
	jmp KEYBOARD_TO_ASCII.inverse
	
KEYBOARD_TO_ASCII.inverse:
	; Get inverse
	mov EAX, 0
	mov Al, Bl
	mov Bl, [EAX + ASCII_INVERSE - 0x20]
	
KEYBOARD_TO_ASCII.end:
	pop EAX
	mov Al, Bl
	
	pop BX
	ret