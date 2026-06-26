; Read from disk Dl using address packet at [DS:SI]
BIOS_DISK_READ:
	push AX
	
	mov Ah, 0x42
	int 0x13
	
	jc BIOS_DISK_READ.error

BIOS_DISK_READ.success:
	push BX
	
	mov BX, BIOS_DISK_READ.STR_SUCCESS_1
	call BIOS_PRINT
	
	mov AX, [DS:SI + 2]
	call BIOS_HEX_PRINT
	
	mov BX, BIOS_DISK_READ.STR_SUCCESS_2
	call BIOS_PRINT
	
	mov Al, Dl
	call BIOS_HEX_PRINT_BYTE
	
	mov BX, BIOS_DISK_READ.STR_SUCCESS_3
	call BIOS_PRINT
	
	mov AX, [DS:SI + 6]
	call BIOS_HEX_PRINT
	
	mov Al, ':'
	mov Ah, 0x0E
	int 0x10
	
	mov AX, [DS:SI + 4]
	call BIOS_HEX_PRINT
	
	call BIOS_PRINT_NEWLINE
	
	pop BX
	pop AX
	ret

BIOS_DISK_READ.error:
	mov BX, BIOS_DISK_READ.STR_ERROR_1
	call BIOS_PRINT
	
	; Drive number
	mov Al, Dl
	call BIOS_HEX_PRINT_BYTE
	
	mov BX, BIOS_DISK_READ.STR_ERROR_2
	call BIOS_PRINT
	
	; Status stored in Ah
	mov Al, Ah
	call BIOS_HEX_PRINT_BYTE
	
	call BIOS_PRINT_NEWLINE
	
	jmp $
BIOS_DISK_READ.STR_SUCCESS_1: db "Successfully read ", 0
BIOS_DISK_READ.STR_SUCCESS_2: db " sectors from drive ", 0
BIOS_DISK_READ.STR_SUCCESS_3: db " to ", 0
BIOS_DISK_READ.STR_ERROR_1: db "Failed to read from drive ", 0
BIOS_DISK_READ.STR_ERROR_2: db " with status ", 0