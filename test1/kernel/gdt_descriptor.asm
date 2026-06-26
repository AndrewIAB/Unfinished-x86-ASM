; HATE !!!!!!!1!!!1!11111!!! >>:33

GDT:
GDT.null:
	dd 0x0
	dd 0x0
GDT.code:
	; Limit low 16 bits
	dw 0xffff
	; Base low 16 bits
	dw 0x0
	; Base bits 16-19
	db 0x0
	; 1st flags | Type flags
	db 0b10011011
	; 2nd flags | Limit high 4 bits
	db 0b11001111
	; Base bits 19-23
	db 0x0
GDT.data:
	; Limit low 16 bits
	dw 0xffff
	; Base low 16 bits
	dw 0x0
	; Base bits 16-19
	db 0x0
	; 1st flags | Type flags
	db 0b10010011
	; 2nd flags | Limit high 4 bits
	db 0b11001111
	; Base bits 19-23
	db 0x0
	
GDT.end:

GDT.descriptor:
	; GDT Size
	dw GDT.end - GDT - 1
	; GDT address
	dd GDT
	
NULL_SEG equ GDT.null - GDT
CODE_SEG equ GDT.code - GDT
DATA_SEG equ GDT.data - GDT
