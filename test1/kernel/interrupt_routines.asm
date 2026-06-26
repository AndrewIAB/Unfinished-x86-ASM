; Master PIC address
PIC_1 equ 0x20
; Slave PIC address
PIC_2 equ 0xA0
; END OF INTERRUPT
PIC_EOI equ 0x20
; Unused IO address to delay IO
IO_WAIT_ADDR equ 0x80

ICW1_ICW4		equ 0x01		; Indicates that ICW4 will be present
ICW1_SINGLE		equ 0x02		; Single (cascade) mode
ICW1_INTERVAL4	equ 0x04		; Call address interval 4 (8)
ICW1_LEVEL		equ 0x08		; Level triggered (edge) mode
ICW1_INIT		equ 0x10		; Initialization - required!

ICW4_8086		equ 0x01		; 8086/88 (MCS-80/85) mode
ICW4_AUTO		equ 0x02		; Auto (normal) EOI
ICW4_BUF_SLAVE	equ 0x08		; Buffered mode/slave
ICW4_BUF_MASTER	equ 0x0C		; Buffered mode/master
ICW4_SFNM		equ 0x10		; Special fully nested (not)

PIC_READ_IRR	equ 0x0a		; OCW3 irq ready next CMD read
PIC_READ_ISR	equ 0x0b		; OCW3 irq service next CMD read

IO_WAIT:
	push AX
	mov Al, 0
	out IO_WAIT_ADDR, Al
	pop AX
	ret

; Init PIC with PIC_1 offset of Bl and PIC_2 offset of Bh
PIC_INIT:
	push AX
	
	; Read + save masks
	in Al, (PIC_1 + 1)
	mov Ah, Al
	in Al, (PIC_2 + 1)
	
	; Ah = PIC_1 mask
	; Al = PIC_2 mask
	
	push AX
		mov Ah, 0x0
	
		; Start Initialization
		mov Al, ICW1_INIT
		or Al, ICW1_ICW4
		out PIC_1, Al
		
		call IO_WAIT
		out PIC_2, Al
		
		call IO_WAIT
		; ICW2
		; Set offsets
		mov Al, Bl
		out (PIC_1 + 1), Al
		call IO_WAIT
		mov Al, Bh
		out (PIC_2 + 1), Al
		
		call IO_WAIT
		; ICW3
		; Tell PIC_1 (Master) that PIC_2 (Slave) is at IRQ2 (0000 0100)
		mov Al, 4
		out (PIC_1 + 1), Al
		call IO_WAIT
		; Tell PIC_2 (Slave) its "cascade identity" (?) (0000 0010)
		mov Al, 2
		out (PIC_2 + 1), Al
		
		call IO_WAIT
		; ICW4
		; Use 8086 mode
		mov Al, ICW4_8086
		out (PIC_1 + 1), Al
		call IO_WAIT
		out (PIC_2 + 1), Al
		
		call IO_WAIT
	pop AX
	
	; Restore masks saved earlier
	push AX
		mov Al, Ah
		out (PIC_1 + 1), Al
	pop AX
	out (PIC_2 + 1), Al
	
	pop AX
	ret

; Disable external PIC, perhaps for local APIC and IOAPIC
PIC_DISABLE:
	push AX
	
	mov Al, 0xff
	out (PIC_1 + 1), Al
	out (PIC_2 + 1), Al
	
	pop AX
	ret

; Get register Al from PIC 1 and PIC 2 and return back to Ah:Al (PIC 1:PIC 2)
PIC_GET_IRQ_REG:
	out PIC_1, Al
	out PIC_2, Al
	
	in Al, PIC_2
	mov Ah, Al
	in Al, PIC_1
	ret

INT_EXCEPTION_NOCODE:
	mov EAX, 0
	push EAX
INT_EXCEPTION_CODE:
INT_EXCEPTION_HANDLE:
	; Code
	pop ECX
	pop EDX
	
	; BX = interrupt code
	
	; Complete strings
	mov EDI, INT_EXCEPTION_HANDLE.string1.val1
	mov EAX, EDX
	call STR_FROM_HEX_DWORD
	
	mov EDI, INT_EXCEPTION_HANDLE.string1.val2
	mov EAX, [EDX]
	call STR_FROM_HEX_DWORD
	
	mov EDI, INT_EXCEPTION_HANDLE.string1.val3
	; Interrupt code
	mov AX, BX
	call STR_FROM_HEX_BYTE
	
	mov EDI, INT_EXCEPTION_HANDLE.string2.val1
	mov EAX, ECX
	call STR_FROM_HEX_WORD
	
	; Move for first line
	mov BX, (TTY_NUM_LINES / 2 * TTY_LINE_LENGTH) + (TTY_LINE_LENGTH / 2) - 31
	mov [OS_CURSOR], BX
	mov Bl, 0x4F
	mov [OS_CURSOR_COLOR], Bl
	
	; Print string 1
	mov ESI, INT_EXCEPTION_HANDLE.string1
	call T_PRINT_STR
	
	; Move for string 2
	mov BX, ((TTY_NUM_LINES / 2 + 1) * TTY_LINE_LENGTH) + (TTY_LINE_LENGTH / 2) - 15
	mov [OS_CURSOR], BX

	; Print string 2
	mov ESI, INT_EXCEPTION_HANDLE.string2	
	call T_PRINT_STR
	

	call VGA_DISABLE_CURSOR

	; Never return (for now?)
	jmp $
INT_EXCEPTION_HANDLE.string1:
	db "An exception has occured at ["
INT_EXCEPTION_HANDLE.string1.val1: times 8 db 0
	db "]!! ("
INT_EXCEPTION_HANDLE.string1.val2: times 8 db 0
	db ") {"
INT_EXCEPTION_HANDLE.string1.val3: times 2 db 0
	db "}"
	db 0

INT_EXCEPTION_HANDLE.string2:
	db "Exception code: "
INT_EXCEPTION_HANDLE.string2.val1: times 4 db 0
	db 0

INT_RESERVED_UNKNOWN:
	jmp $

INT_LOW_END:
INT_PIC_1_EOI:
	push AX
	mov Al, PIC_EOI
	out PIC_1, AL
	pop AX
	iretd

INT_HIGH_END:
INT_PIC_1_2_EOI:
	push AX
	mov Al, PIC_EOI
	out PIC_2, Al
	out PIC_1, AL
	pop AX
	iretd

INT_SPURIOUS_HIGH:
	push AX
	mov AX, NUM_SPURIOUS
	inc AX
	mov [NUM_SPURIOUS], AX
	pop AX
	
	jmp INT_PIC_1_2_EOI

INT_SPURIOUS_LOW:
	push AX
	mov AX, NUM_SPURIOUS
	inc AX
	mov [NUM_SPURIOUS], AX
	pop AX
	
	iretd

INT_KEYBOARD:
	pushf
	push AX
	
	in Al, 0x60

	cmp Al, 0x0
	je INT_KEYBOARD.end

	; Check if extended byte previously recieved
	; Continue if EXTENDED RECIEVED BIT = 0
	mov Ah, [KEYBOARD_STATE]
	and Ah, 1 << KEYBOARD_EXTENDED_SHIFT
	jnz INT_KEYBOARD.push_extended
	; Check if extended byte currently recieved
	; Continue if Al = 0xE0
	cmp Al, 0xE0
	jne INT_KEYBOARD.normal
	
	; Set extended byte recieved flag
INT_KEYBOARD.extended_set:
	; Get keyboard state
	mov Ah, [KEYBOARD_STATE]
	; Set bit
	or Ah, 1 << KEYBOARD_EXTENDED_SHIFT
	; Set keyboard state
	mov [KEYBOARD_STATE], Ah
	
	jmp INT_KEYBOARD.end
	
	; Push extended byte
INT_KEYBOARD.push_extended:
	push AX
	mov Ah, 0xE0
	call KEYBOARD_SET_STATE
	pop AX

	call KEYBOARD_PUSH
	mov Al, 0xE0
	call KEYBOARD_PUSH
	; Restore input code
	mov Al, Ah
	
	; Get keyboard state
	mov Ah, [KEYBOARD_STATE]
	; Unset bit
	and Ah, !(1 << KEYBOARD_EXTENDED_SHIFT)
	; Set keyboard state
	mov [KEYBOARD_STATE], Ah
	
	jmp INT_KEYBOARD.end
	
	; Plain keyboard push call
INT_KEYBOARD.normal:
	push AX
	mov Ah, 0x0
	call KEYBOARD_SET_STATE
	pop AX
	
	call KEYBOARD_PUSH

	; Baiiii :3
INT_KEYBOARD.end:
	pop AX
	popf
	jmp INT_LOW_END

; IRQ 7
INT_LPT1:
	push AX
	mov Al, PIC_READ_ISR
	call PIC_GET_IRQ_REG
	
	cmp AX, 0
	pop AX
	je INT_SPURIOUS_LOW
	
	iretd

; IRQ 15
INT_SECONDARY_ATA_DISK:
	push AX
	mov Al, PIC_READ_ISR
	call PIC_GET_IRQ_REG
	
	cmp AX, 0
	pop AX
	je INT_SPURIOUS_HIGH
	
	iretd