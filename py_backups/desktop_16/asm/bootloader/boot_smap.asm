; Functions for using the SMAP structures loaded in real mode

PRINT_SMAP_STRUCT:
	push EAX
	push EBX
	pushf
	
	mov EBX, HEX_DWORD_TO_STR.STR

	mov EAX, [EDX + 4]
	call HEX_DWORD_TO_STR
	call TTY_PRINT
	mov EAX, [EDX + 0]
	call HEX_DWORD_TO_STR
	call TTY_PRINT

	mov al, ' '
	call TTY_PRINT_CHAR

	mov EAX, [EDX + 12]
	call HEX_DWORD_TO_STR
	call TTY_PRINT
	mov EAX, [EDX + 8]
	call HEX_DWORD_TO_STR
	call TTY_PRINT

	mov al, ' '
	call TTY_PRINT_CHAR

	mov EAX, [EDX + 16]
	call HEX_DWORD_TO_STR
	call TTY_PRINT

	mov al, ' '
	call TTY_PRINT_CHAR

	mov EAX, [EDX + 20]
	call HEX_DWORD_TO_STR
	call TTY_PRINT
	
	; Print space
	mov al, ' '
	call TTY_PRINT_CHAR
	
	; Set ahead of time in case this value isnt valid
	mov EBX, 0
	; Value to test
	mov EAX, [EDX + 16]
	
	; Printing region type
	
	cmp EAX, 1
	je .PRINT_FREE
	
	cmp EAX, 2
	je .PRINT_RESERVED
	
	cmp EAX, 3
	je .PRINT_ACPI_RECL
	
	cmp EAX, 4
	je .PRINT_ACPI_NVS
	
	cmp EAX, 5
	je .PRINT_BAD_MEM
.END_PRINT:
	; Skip if value wasnt valid
	cmp EBX, 0
	je .END
	
	call TTY_PRINT
.END:
	popf
	pop EBX
	pop EAX
	ret
.PRINT_FREE:
	mov EBX, .PRINT_FREE_STR
	jmp .END_PRINT
.PRINT_FREE_STR:
	db "(Usable/Free)", 0
.PRINT_RESERVED:
	mov EBX, .PRINT_RESERVED_STR
	jmp .END_PRINT
.PRINT_RESERVED_STR:
	db "(Reserved)", 0
.PRINT_ACPI_RECL:
	mov EBX, .PRINT_ACPI_RECL_STR
	jmp .END_PRINT
.PRINT_ACPI_RECL_STR:
	db "(ACPI reclaimable memory)", 0
.PRINT_ACPI_NVS:
	mov EBX, .PRINT_ACPI_NVS_STR
	jmp .END_PRINT
.PRINT_ACPI_NVS_STR:
	db "(ACPI NVS memory)", 0
.PRINT_BAD_MEM:
	mov EBX, .PRINT_BAD_MEM_STR
	jmp .END_PRINT
.PRINT_BAD_MEM_STR:
	db "(Bad memory)", 0
	
PRINT_SMAPS:
	push EAX
	push ECX
	push EDX
	pushf
	
	; Number of smap structures
	mov ECX, [0x500]
	; Start reading after 8-byte aligned smaps
	; Doesnt really need to be 8-byte aligned tbh
	mov EDX, 0x508
.LOOP:
	cmp ECX, 0
	je .END

	call PRINT_SMAP_STRUCT

	; Newline
	mov al, 0xA
	call TTY_PRINT_CHAR

	add EDX, 24

	loop .LOOP
.END:
	popf
	pop EDX
	pop ECX
	pop EAX
	ret