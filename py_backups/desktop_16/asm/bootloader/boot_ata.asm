; Simple bootloader ATA driver

ATA_PRIMARY_IO_BASE equ 0x1F0
; Not really using this, as the primary is where the boot disk should be
ATA_SECONDARY_IO_BASE equ 0x170

;Device control / Alternate status
ATA_PRIMARY_CONTROL_BASE equ 0x3F6
ATA_SECONDARY_CONTROL_BASE equ 0x3F6

; Offsets from IO base

ATA_IO_DATA_OFF equ 0
ATA_IO_ERROR_OFF equ 1
ATA_IO_FEATURES_OFF equ 1
ATA_IO_SECTOR_COUNT_OFF equ 2
ATA_IO_LBA_LOW_OFF equ 3
ATA_IO_LBA_MID_OFF equ 4
ATA_IO_LBA_HIGH_OFF equ 5
; Select drive / head
; Bit 7 always set
; Bit 6 uses LBA addressing if set
; Bit 5 always set
; Bit 4 selects drive number
; Bit 0-3 is bit 0-3 od head number in CHS and 24-27 of block number in LBA
ATA_IO_DRIVE_HEAD_OFF equ 6
ATA_IO_STATUS_OFF equ 7
ATA_IO_COMMAND_OFF equ 7

; Offsets from control base

; Same as regular status, but doesn't affect interrupts
; Doesn't really matter here, since interrupts aren't being handled
ATA_CONTROL_ALT_STATUS_OFF equ 0
ATA_CONTROL_DEVICE_CONTROL equ 0
ATA_CONTROL_DRIVE_ADDRESS equ 1

ATA_CMD_IDENTIFY equ 0xEC
ATA_CMD_READ_SECTORS equ 0x20

ATA_TIMEOUT_INC equ 0x100000

ATA_DRIVER_SECTOR_BUFFER equ 0x1000
ATA_BLOCK_WORD_COUNT equ 4096 / 2

; In memory / statically allocated

ATA_SECTOR_WORDS: dd 0

; Evil fucked up method to create 420 ns delay to give drive time to process command
; Must be done after a device select
; Sets al to last read status
ATA_DELAY:
	push DX

	mov DX, ATA_PRIMARY_CONTROL_BASE + ATA_CONTROL_ALT_STATUS_OFF

	; FIFTEEN reads
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	in al, DX
	; Only using the value from this one
	in al, DX
	
	pop DX	
	ret

ATA_BSY_WAIT:
	push EAX
	push ECX
	push EDX
	pushf
	
	mov ECX, 0
	mov DX, ATA_PRIMARY_CONTROL_BASE
.LOOP:
	inc ECX
	cmp ECX, ATA_TIMEOUT_INC
	jge .END

	in al, DX
	; BSY
	test al, 0b10000000
	; Jump while BSY
	jnz .LOOP
.END:	
	popf
	pop EDX
	pop ECX
	pop EAX
	ret

ATA_DRQ_WAIT:
	push EAX
	push ECX
	push EDX
	pushf
	
	mov ECX, 0
	mov DX, ATA_PRIMARY_CONTROL_BASE
.LOOP:
	inc ECX
	cmp ECX, ATA_TIMEOUT_INC
	jge .END

	in al, DX
	; DRQ / Has PIO data to transfer or is awaiting data
	test al, 0b00001000
	; Jump while no DRQ
	jz .LOOP
.END:	
	popf
	pop EDX
	pop ECX
	pop EAX
	ret

; Init ATA drive
ATA_INIT:
	push EAX
	push ECX
	push EDX
	
	; Read regular status
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_STATUS_OFF
	in al, DX
	; Test if drive is connected
	cmp al, 0xFF
	jne .DRIVE_ON
	
	mov EBX, .DRIVE_NOT_CON_STR
	call TTY_PRINT
	; Hang
	jmp $
.DRIVE_ON:
	; Set to drive 0 ("master" drive) in LBA mode
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_DRIVE_HEAD_OFF
	mov al, 0b11100000
	out DX, al
	
	; Status wait
	; Sets al to status (Not really using this lol)
	call ATA_DELAY
	; Wait for bsy flag to clear
	call ATA_BSY_WAIT
	
	; HACK: Should probably do a software reset here
	
	; Need to clear these before running identify command
	
;	mov AX, 0
;	
;	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_SECTOR_COUNT_OFF
;	out DX, AX
;	call ATA_BSY_WAIT
;	
;	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_LBA_LOW_OFF
;	out DX, AX
;	call ATA_BSY_WAIT
;	
;	
;	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_LBA_MID_OFF
;	out DX, AX
;	call ATA_BSY_WAIT
;	
;	
;	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_LBA_HIGH_OFF
;	out DX, AX
;	call ATA_BSY_WAIT
;	
;	; Identify command
;	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_COMMAND_OFF
;	mov al, ATA_CMD_IDENTIFY
;	out DX, al
;	
;	call ATA_BSY_WAIT
;	call ATA_DRQ_WAIT
;
;	; Wait for drive to be ready
;	
;	mov DX, ATA_PRIMARY_CONTROL_BASE + ATA_CONTROL_ALT_STATUS_OFF
;.RDY_LOOP:
;	in al, DX
;	; RDY
;	test al, 0b01000000
;	jz .RDY_LOOP
;	
;	; Get identify data
;	
;	mov ECX, 0
;	; ATA PIO data address
;	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_DATA_OFF
;.IDENTIFY_LOOP:
;	in AX, DX
;	mov [.IDENTIFY_RESULT + ECX], AX
;	inc ECX
;	inc ECX
;	cmp ECX, 512
;	jne .IDENTIFY_LOOP
	
	; TODO: USE IDENTIFY DATA
	
	; Get sector size
	; Clear registers first
	
	xor EAX, EAX
	
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_LBA_LOW_OFF
	out DX, al
	call ATA_BSY_WAIT
	
	
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_LBA_MID_OFF
	out DX, al
	call ATA_BSY_WAIT
	
	
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_LBA_HIGH_OFF
	out DX, al
	call ATA_BSY_WAIT
	
	; Read 1 sector
	mov AX, 1
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_SECTOR_COUNT_OFF
	out DX, al
	call ATA_BSY_WAIT

	; Print
	mov EBX, .READING_STR
	call TTY_PRINT

	; Read sectors command
	mov al, ATA_CMD_READ_SECTORS
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_COMMAND_OFF
	out DX, al
	
	; Delay after a command
	call ATA_DELAY
	
	; Check for error
	mov DX, ATA_PRIMARY_CONTROL_BASE + ATA_CONTROL_ALT_STATUS_OFF
	in al, DX
	test al, 0b00000001
	jz .NO_ERROR_READ

	mov EBX, .DRIVE_ERR_READ_STR
	call TTY_PRINT
	jmp $
.NO_ERROR_READ:	
	; Wait for data to become available
	call ATA_DRQ_WAIT
	
	; Print
	mov EBX, .READ_DRQ_DONE_STR
	call TTY_PRINT
	
	; Read count
	mov ECX, 0
.READ_LOOP:
	; Read word
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_DATA_OFF
	in AX, DX
	
	inc ECX
	
	; Check for more bytes
	mov DX, ATA_PRIMARY_CONTROL_BASE + ATA_CONTROL_ALT_STATUS_OFF
	in al, DX
	; DRQ
	test al, 0b00001000
	; If still set
	jnz .READ_LOOP
	
	; Store for future calls
	mov [ATA_SECTOR_WORDS], ECX
	
	mov EAX, ECX
	mov EBX, HEX_DWORD_TO_STR.STR
	call HEX_DWORD_TO_STR
	call TTY_PRINT
	
	; Newline
	mov al, 0xA
	call TTY_PRINT_CHAR

	pop EDX
	pop ECX
	pop EAX
	ret
.READING_STR:
	db "Doing a test-read on the first sector", 0xA, 0
.READ_DRQ_DONE_STR:
	db "Reading...", 0xA, 0
.DRIVE_ERR_READ_STR:
	db "Error with Read Sectors command", 0
.DRIVE_NOT_CON_STR:
	db "Primary HDD not connected/detected", 0
.IDENTIFY_RESULT:
	times 256 dw 0

; Read sector EAX to empty memory at 0x1000
ATA_READ_SECTOR:
	push EAX
	push EBX
	push ECX
	push EDI
	pushf
	
	; Get lower 8 bytes of EAX
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_LBA_LOW_OFF
	out DX, al
	call ATA_BSY_WAIT
	
	; Next 8 bytes
	shr EAX, 8
	
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_LBA_MID_OFF
	out DX, al
	call ATA_BSY_WAIT
	
	; Next 8
	shr EAX, 8
	
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_LBA_HIGH_OFF
	out DX, al
	call ATA_BSY_WAIT
	
	; One sector
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_SECTOR_COUNT_OFF
	mov al, 1
	out DX, al
	call ATA_BSY_WAIT
	
	; Execute Read Sectors command
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_COMMAND_OFF
	mov al, ATA_CMD_READ_SECTORS
	out DX, al
	
	; Delay after a command (before bsy wait?)
	call ATA_DELAY
	; Wait for busy to go low
	call ATA_BSY_WAIT
	; Delay after a command
	call ATA_DELAY
	
	; Check for error
	mov DX, ATA_PRIMARY_CONTROL_BASE + ATA_CONTROL_ALT_STATUS_OFF
	in al, DX
	test al, 0b00000001
	jz .NO_ERROR_READ

	mov EBX, .DRIVE_ERR_READ_STR
	call TTY_PRINT
	jmp $
	; No errors executing command
.NO_ERROR_READ:	
	; Wait for data to become available
	call ATA_DRQ_WAIT
	
	; Read words
	mov EDI, ATA_DRIVER_SECTOR_BUFFER
.LOOP:
	mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_DATA_OFF
	in AX, DX
	
	mov [EDI], AX
	inc EDI
	inc EDI
	
	mov DX, ATA_PRIMARY_CONTROL_BASE + ATA_CONTROL_ALT_STATUS_OFF
	in al, DX
	
	; Error test
	test al, 0b00000001
	jnz .ERROR_LOOP
	
	; DRQ test
	test al, 0b00001000
	jnz .LOOP

	popf
	pop EDI
	pop ECX
	pop EBX
	pop EAX
	ret
.ERROR_LOOP:
	mov EBX, .DRIVE_ERR_LOOP_STR
	call TTY_PRINT
	jmp $
.DRIVE_ERR_LOOP_STR:
	db "Error in read loop", 0
.DRIVE_ERR_READ_STR:
	db "Error with Read Sectors command.", 0

; Read block EAX to EDI
; Block is 4096 bytes
ATA_READ_BLOCK:
	push EAX
	push ECX
	push EBX
	push EDI
	push ESI
	pushf
	
	; Convert to sector idx
	shl EAX, 3
	; Word count for block
	mov ECX, ATA_BLOCK_WORD_COUNT
.LOOP:
	call ATA_READ_SECTOR
	inc EAX
	
	mov EBX, [ATA_SECTOR_WORDS]
	
	push ECX
	push EDI
		mov ESI, ATA_DRIVER_SECTOR_BUFFER
		
		mov ECX, EBX
		; Convert to dwords
		shr ECX, 1
		
		rep movsd
	pop EDI
	pop ECX
	
	sub ECX, EBX
	shl EBX, 1
	add EDI, EBX
	shr EBX, 1
	
	cmp ECX, EBX
	jg .LOOP
.REMAINDER:
	call ATA_READ_SECTOR
	
	push ECX
	push EDI
		mov ESI, ATA_DRIVER_SECTOR_BUFFER
		
		; ECX = Remaining/unread words
		; Convert to dwords
		shr ECX, 1
		
		rep movsd
	pop EDI
	pop ECX
.END:
	popf
	pop ESI
	pop EDI
	pop EBX
	pop ECX
	pop EAX
	ret
