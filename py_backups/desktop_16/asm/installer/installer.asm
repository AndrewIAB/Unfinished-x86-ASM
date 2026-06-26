[BITS 16]
[ORG 0x7C00]

HDD_DRIVE equ 0x80

ATA_PRIMARY_IO_BASE equ 0x1F0
ATA_PRIMARY_CONTROL_BASE equ 0x3F6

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

; Same as regular status, but doesn't affect interrupts
; Doesn't really matter here, since interrupts aren't being handled
ATA_CONTROL_ALT_STATUS_OFF equ 0
ATA_CONTROL_DEVICE_CONTROL equ 0
ATA_CONTROL_DRIVE_ADDRESS equ 1

SCREEN_BUFFER equ 0x500

SCREEN_HEIGHT equ 25
SCREEN_WIDTH equ 80

BLACK_ON_WHITE equ 0xF0
GREY_ON_BLUE equ 0x17

SECTOR_SIZE equ 0x200
DISK_SECTOR_USABLE equ 0x200 - 8

mov BP, 0x7C00-1
mov SP, BP

mov AX, 0
mov SS, AX
mov DS, AX
mov CS, AX
mov ES, AX
mov FS, AX
mov GS, AX
mov FS, AX

mov [BOOT_DRIVE], Dl

; Disable interrupts so the drive doesn't trigger any
cli

mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_STATUS_OFF
in Al, DX
; Disk not connected
cmp Al, 0xFF
jne READ_DISK

mov BX, DISK_NOT_CONNECTED_STR
call PRINT_STR
jmp $

DISK_NOT_CONNECTED_STR: db "Primary drive controller not connected.", 0

READ_DISK:

; Re-enable interrupts
sti

; Read sectors
mov Ah, 2
; # Sectors
; Read up to bootsector
mov Al, BOOTSECT_SECTOR
; Sector 2 cylinder 0
mov CX, 2
; Head 0
mov Dh, 0
; Boot drive
mov Dl, [BOOT_DRIVE]
; Read-to addressing
mov BX, START_EXT
; Execute command
int 0x13

jnc START_EXT

mov BX, FAILED_READ_STR
call PRINT_STR
jmp $

FAILED_READ_STR: db "Failed to read", 0

%include "asm\\bootsect_subroutines.asm"

COPY_SCREEN_BUFFER:
	pusha
	
	mov SI, 0
	mov DS, SI
	mov SI, SCREEN_BUFFER
	
	mov DI, 0xb800
	mov ES, DI
	mov DI, 0
	
	mov CX, SCREEN_WIDTH * SCREEN_HEIGHT
	
	rep movsw
	
	popa
	ret
	
CLEAR_SCREEN_BUFFER:
	pusha
	pushf
	
	mov AX, 0
	mov ES, AX
	mov CX, SCREEN_WIDTH * SCREEN_HEIGHT
	mov DI, SCREEN_BUFFER
	rep stosw
	
	popf
	popa
	ret

%include "asm\\installer\\trig_table.asm"

DRAW_SEMI:
	pusha
	pushf

	mov BX, 0
	.LOOP:
	push BX

	mov Ah, [SEMI_CIRCLE_TABLE + BX]
	mov Al, SCREEN_HEIGHT - 1
	sub Al, Ah
	; Al = height
	; Translate height to coordinate using BX as X-Position
	; Y * Width + X
	mov DX, 0
	mov Ah, 0
	mov CX, SCREEN_WIDTH
	mul CX
	add AX, BX
	; Now double since the screen buffer is stored as 2 bytes per character
	shl AX, 1

	mov Ch, 0x0F
	mov Cl, 0xFE
	mov BX, SCREEN_BUFFER
	add BX, AX
	mov [BX], CX

	pop BX
	inc BX
	cmp BX, 80
	jne .LOOP

	popf
	popa
	ret

BOOT_DRIVE: db 0

times 510-($-$$) db 0
dw 0xAA55

START_EXT:

; Disable cursor
mov ah, 0x1
mov CX, 0x2607
int 0x10

START_MENU_BOX_LOOP:
; Menu box selected
mov Al, 0

; Draw first frame
jmp MENU_BOX_LOOP.DRAW

MENU_BOX_LOOP:
push AX

mov BX, 0

; Get buffer status
mov Ah, 1
int 0x16
; Check if key pressed
jz .NO_KEY

; Get key
xor AX, AX
int 0x16
; Move key data to BX
mov BX, AX

pop AX
jmp .PROCESS_KEY

.NO_KEY:
pop AX
; Don't bother redrawing
jmp MENU_BOX_LOOP

.PROCESS_KEY:

; Left
cmp BX, 0x4B00
je .MOVE_LEFT
; Right
cmp BX, 0x4D00
je .MOVE_RIGHT
; Enter
cmp BX, 0x1C0D
je .PROCESS_MENU

.DRAW:
call CLEAR_SCREEN_BUFFER

mov BX, AX
mov Bh, 0x0F
add Bl, '0'
mov [SCREEN_BUFFER], BX

call DRAW_SEMI
mov BX, BSTR_LIST
mov Ah, 0
add BX, AX
add BX, AX
mov BX, [BX]
call DRAW_BOX
call COPY_SCREEN_BUFFER

jmp MENU_BOX_LOOP

.MOVE_LEFT:
mov Ah, 0
cmp AX, 0
je MENU_BOX_LOOP
dec Al
jmp .DRAW

.MOVE_RIGHT:
mov Ah, 0
cmp AX, 2
je MENU_BOX_LOOP
inc Al
jmp .DRAW

.PROCESS_MENU:
cmp Al, 0
je START_INSTALL
cmp Al, 2
je START_OPTIONS

jmp MENU_BOX_LOOP

BSTR_LIST:
	dw INSTALL_HDD1_BSTR
	dw LOAD_LIVE_BSTR
	dw OPTIONS_BSTR

INSTALL_HDD1_BSTR:
	db 17, 2 ; Box size
	db 8, "Install to HDD1", 0xD
	db 0, 0xD
	db 6, "(", 0x10, ", ENTER)", 0x0

LOAD_LIVE_BSTR:
	db 19, 2 ; Box size
	db 9, "Load live install", 0xD
	db 0, 0xD
	db 7, "(", 0x11, ", ", 0x10, ", ENTER)", 0x0

OPTIONS_BSTR:
	db 10, 2
	db 5, "Options", 0xD
	db 0, 0xD
	db 6, "(", 0x11, ", ENTER)", 0x0

; Each line starts with the X offset (half of the line length)
; Draws text at BX with height at Cl
; Separte lines with 0xD
DRAW_BOX_TEXT:
	pusha
	pushf
	
	mov Ch, SCREEN_HEIGHT
	sub Ch, Cl
	mov Cl, Ch
	
	xor DX, DX
	xor Ch, Ch
	mov AX, CX
	mov CX, 2
	div CX
	; Add remainder
	; sub AX, DX
	; Don't overlap border
	inc AX
	
	; Move back into Cl
	mov Cl, Al
.LINE_LOOP:
	; Y offset * Width
	mov AX, SCREEN_WIDTH
	xor DX, DX
	xor Ch, Ch
	mul CX
	; X offset
	xor DX, DX
	mov Dh, [BX]
	dec Dx
	inc BX
	; Need to be offset from center
	mov Dl, SCREEN_WIDTH / 2
	sub Dl, Dh
	xor Dh, Dh
	; Width * Y + X
	add AX, DX
	; To get offset in words
	shl AX, 1
	; Add to screen buffer to get address
	mov DI, SCREEN_BUFFER
	add DI, AX
.CHAR_LOOP:
	push AX
		xor AX, AX
		mov Al, [BX]
		inc BX

		cmp Al, 0x0
		je .END
		cmp Al, 0xD
		je .CHAR_LOOP_END
		
		mov Ah, BLACK_ON_WHITE
		
		mov [DI], AX
		inc DI
		inc DI
	pop AX
	jmp .CHAR_LOOP
.CHAR_LOOP_END:
	pop AX
	inc Cl
	jmp .LINE_LOOP
.END:
	pop AX
	
	popf
	popa
	ret
	
; Set Al to box character for left hand side
; %1 Current local Y
; %2 Box height
; %3 Top character
; %4 Middle character
; %5 Bottom character
%macro m_boxchar 5
	push BX
	push CX
	pushf
	
	; Current Y
	mov Bl, %1
	; Height
	mov Bh, %2
	
	; Default value
	mov Al, %4 ; Vertical box drawing double line
	
	mov Ch, Ah
	push CX
	
	mov Ch, 0
	mov Cl, %3
	cmp Bl, Bh
	cmove AX, CX
	mov Cl, %5
	cmp Bl, 1
	cmove AX, CX
	
	pop CX
	mov Ah, Ch
	
	popf
	pop CX
	pop BX
%endmacro

; Draw box with text from address at BX
; BX starts with a two bytes denoting box width and height respectively
DRAW_BOX:
	pusha
	pushf
	
	push BP
	mov BP, SP
	sub SP, 3

	; Width
	mov Al, [BX]
	inc Al
	inc Al
	mov [BP - 1], Al
	inc BX

	; Height
	mov Ah, [BX]
	inc Ah
	; Really Y-Pos
	mov [BP - 2], Ah
	; Height
	mov [BP - 3], Ah
	inc BX
	
	push BX
	
	; Get w/2 and h/2
	mov BX, AX
	shr Bl, 1
	shr Bh, 1
	
	; Start pos X
	mov Al, SCREEN_WIDTH / 2
	sub Al, Bl
	; Start pos Y
	mov Ah, SCREEN_HEIGHT / 2
	sub Ah, Bh

	pop BX
.LOOP:
	push AX
		push AX
			mov Al, Ah
			mov Ah, 0
			mov DX, 0
			mov CX, SCREEN_WIDTH
			mul CX
			mov DI, AX
		pop AX
		push AX
		mov Ah, 0
		add DI, AX
		pop AX
		shl DI, 1
		add DI, SCREEN_BUFFER
	    
		mov Ah, BLACK_ON_WHITE
		
		m_boxchar [BP - 2], [BP - 3], 0xC9, 0xBA, 0xC8
		mov [DI], AX
		inc DI
		inc DI
		
		; Middle character
		m_boxchar [BP - 2], [BP - 3], 0xCD, ' ', 0xCD
		
		mov Cl, [BP - 1]
		dec Cl
		dec Cl
		mov Ch, 0
		rep stosw
		
		m_boxchar [BP - 2], [BP - 3], 0xBB, 0xBA, 0xBC
		mov [DI], AX
	pop AX
	
	; Incremnt Y pos
	inc Ah
	
	; Height
	mov Cl, [BP - 2]
	dec Cl
	mov [BP - 2], Cl
	
	mov Ch, 0
	cmp CX, 0
	jg .LOOP
	
	; Draw text for box
	mov Cl, [BP - 3]
	call DRAW_BOX_TEXT
	
	add SP, 3
	pop BP
	
	popf
	popa
	ret

DRIVE_TYPE_LBA_48	 	equ 0b001
DRIVE_TYPE_SATA			equ 0b010

DRIVE_COPY_BUFFER equ 0x1500

; %1 A
; %2 B
%macro divval 2
	push BX
	push DX
	pushf
	
	mov AX, %1
	mov DX, 0
	mov BX, %2
	div BX
	
	popf
	pop DX
	pop BX
%endmacro

; %1 A
; %2 B
%macro modval 2
	push BX
	push DX
	pushf
	
	mov AX, %1
	mov DX, 0
	mov BX, %2
	div BX
	mov AX, DX
	
	popf
	pop DX
	pop BX
%endmacro

; %1 A
; %2 B
%macro mulval 2
	push BX
	push DX
	pushf
	
	mov AX, %1
	mov DX, 0
	mov BX, %2
	mul BX
	
	popf
	pop DX
	pop BX
%endmacro

; %1 LBA
; %2 SECTORS PER TRACK
; %3 HEADS PER CYLINDER
%macro lba2chs 3
	push AX
	push BX
	pushf
	
	; Sector (AX)
	push BX
	push CX
	push DX
		xor EDX, EDX
		xor EBX, EBX
		mov EAX, %1
		mov Bl, %2
		div EBX
		mov AX, DX
		inc AX
	pop DX
	pop CX
	pop BX
	
	; Cylinder (BX)
	push AX
	push CX
	push DX
		xor EDX, EDX
		xor ECX, ECX
		xor EAX, EAX
		mov Al, %2
		mov Cl, %3
		mul CX
		xor ECX, ECX
		mov CX, AX
		xor EDX, EDX
		mov EAX, %1
		div ECX
		mov BX, AX
	pop DX
	pop CX
	pop AX
	
	; Head (CX)
	push AX
	push BX
	push DX
		xor EDX, EDX
		xor EBX, EBX
		mov EAX, %1
		mov Bl, %2
		div EBX
		xor EDX, EDX
		xor EBX, EBX
		mov Bl, %3
		div EBX
		mov CX, DX
	pop DX
	pop BX
	pop AX
	
	; Combine
	; Head
	mov Dh, Cl
	; Cylinder
	mov Ch, Bl
	shl Bh, 6
	mov Cl, Bh
	; Sector
	and Al, 0b00111111
	and Cl, 0b11000000
	or Cl, Al
	
	popf
	pop BX
	pop AX
%endmacro

ATA_DELAY:
	push DX
	push CX
	mov DX, ATA_PRIMARY_CONTROL_BASE + ATA_CONTROL_ALT_STATUS_OFF 
	mov CX, 15
.LOOP:
	in Al, DX
	loop .LOOP
	
	pop CX
	pop DX
	ret

START_INSTALL:

ATA_IDENTIFY_BUFFER equ 0x2000

; Hard disk params
%define DRIVE_PARAM_HDD_SECTORS		BP-4*1
%define DRIVE_PARAM_HDD_HEADS 		BP-4*2
; Boot drive params
%define DRIVE_PARAM_BOOT_SECTORS	BP-4*3
%define DRIVE_PARAM_BOOT_HEADS 		BP-4*4

%define DRIVE_PTR_BOOT				BP-4*5
%define DRIVE_PTR_HDD				BP-4*6

%define DRIVE_SIZE_W1				BP-4*7
%define DRIVE_SIZE_W2				BP-4*8
%define DRIVE_SIZE_W3				BP-4*9
%define DRIVE_SIZE_W4				BP-4*10

%define DRIVE_SECTOR_TABLE_SIZE		BP-4*11

mov AX, 0
mov ES, AX

; Enter stack frame
push BP
mov BP, SP
sub SP, 4 * 11

cli

mov Al, 0b11100000
mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_DRIVE_HEAD_OFF
out DX, Al

call ATA_DELAY

; Identify command
mov Al, 0xEC
mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_COMMAND_OFF
out DX, Al

call ATA_DELAY

; Wait for data to be available
mov DX, ATA_PRIMARY_CONTROL_BASE + ATA_CONTROL_ALT_STATUS_OFF
IDENTIFY_WAIT_LOOP:
in Al, DX
test Al, 0b10000000
jnz IDENTIFY_WAIT_LOOP
test Al, 0b00001000
jz IDENTIFY_WAIT_LOOP

; Read identify result
mov CX, 256
mov DX, ATA_PRIMARY_IO_BASE + ATA_IO_DATA_OFF
xor AX, AX
mov ES, AX
mov DI, ATA_IDENTIFY_BUFFER
rep insw

; Restore interrupts
sti

; Test if LBA supported
mov AX, [ATA_IDENTIFY_BUFFER + 49 * 2]
test AX, 1 << 9
; Panic and hang
jz $

INSTALL_STORE_SIZE:

; Test if 48 bit LBA supported
mov AX, [ATA_IDENTIFY_BUFFER + 83 * 2]
test AX, 1 << 10
jnz .STORE_LBA28

.STORE_LBA28:
mov AX, [ATA_IDENTIFY_BUFFER + 60 * 2]
mov [DRIVE_SIZE_W1], AX
mov AX, [ATA_IDENTIFY_BUFFER + 61 * 2]
mov [DRIVE_SIZE_W2], AX
mov AX, 0
mov [DRIVE_SIZE_W3], AX
mov [DRIVE_SIZE_W4], AX

jmp .END

.STORE_LBA48:
mov AX, [ATA_IDENTIFY_BUFFER + 100 * 2]
mov [DRIVE_SIZE_W1], AX
mov AX, [ATA_IDENTIFY_BUFFER + 101 * 2]
mov [DRIVE_SIZE_W2], AX
mov AX, [ATA_IDENTIFY_BUFFER + 102 * 2]
mov [DRIVE_SIZE_W3], AX
mov AX, [ATA_IDENTIFY_BUFFER + 103 * 2]
mov [DRIVE_SIZE_W4], AX

.END:

; Get params
mov Ah, 8
mov Dl, [BOOT_DRIVE]
mov DI, 0
mov ES, DI
int 0x13
; Store
inc Dh
mov [DRIVE_PARAM_BOOT_HEADS], Dh
mov DX, CX
and DX, 0b111111
mov [DRIVE_PARAM_BOOT_SECTORS], Dl

; Get params
mov Ah, 8
mov Dl, HDD_DRIVE
mov DI, 0
mov ES, DI
int 0x13
; Store
inc Dh
mov [DRIVE_PARAM_HDD_HEADS], Dh
mov DX, CX
and DX, 0b111111
mov [DRIVE_PARAM_HDD_SECTORS], Dl

; Set pointers to default values
xor EAX, EAX
mov AX, BOOTSECT_SECTOR
mov [DRIVE_PTR_BOOT], EAX
xor EAX, EAX
mov [DRIVE_PTR_HDD], EAX

; Write bootloader and mbr

; Write MBR
call INSTALL_READ_SECTOR

mov AX, [DRIVE_SIZE_W1]
mov [DRIVE_COPY_BUFFER + 2], AX
mov AX, [DRIVE_SIZE_W2]
mov [DRIVE_COPY_BUFFER + 4], AX
mov AX, [DRIVE_SIZE_W3]
mov [DRIVE_COPY_BUFFER + 6], AX
mov AX, [DRIVE_SIZE_W4]
mov [DRIVE_COPY_BUFFER + 8], AX

mov AX, BOOTLOADER_SIZE
mov [DRIVE_COPY_BUFFER + 0xC], AX

; Store whole 64 bit value
mov AX, [DRIVE_SIZE_W2]
shl EAX, 16
mov AX, [DRIVE_SIZE_W1]
mov BX, [DRIVE_SIZE_W4]
shl EBX, 16
mov BX, [DRIVE_SIZE_W3]
; 3 Shifts (Already shifted 9 times since a sector is 2^9)
mov CX, 3
SHIFT_DRIVE_SIZE_LOOP:
; Clear carry
clc
rcr EBX, 1
rcr EAX, 1
loop SHIFT_DRIVE_SIZE_LOOP

; Only store lower 32 bits because whatever
; Increment incase of (likely) missing sector
inc EAX
; Store for later
; Need to generate after bootloader
mov [DRIVE_COPY_BUFFER + 0xE], EAX
mov [DRIVE_SECTOR_TABLE_SIZE], EAX

call INSTALL_WRITE_SECTOR

WRITE_BOOTLOADER_LOOP:

call INSTALL_READ_SECTOR
call INSTALL_WRITE_SECTOR

call COPY_SCREEN_BUFFER

.WAIT_KEY:
mov AX, 0x0100
int 0x16
jz .WAIT_KEY

.CLEAR_KEYS:
mov AX, 0x0000
int 0x16
mov AX, 0x0100
int 0x16
jnz .CLEAR_KEYS

mov AX, [DRIVE_PTR_HDD]
cmp AX, BOOTSECT_SIZE + BOOTLOADER_SIZE
jl WRITE_BOOTLOADER_LOOP

; Write sector table

mov CX, SECTOR_SIZE / 2
mov AX, 0
mov ES, AX
mov AX, 0xDEAD
mov DI, DRIVE_COPY_BUFFER
rep stosw

; Some weird shit i did 2 weeks ago
; Print some debug values i guess

; Print drive ptr HDD + sector table size as CHS

mov EAX, [DRIVE_PTR_HDD]
mov EBX, [DRIVE_SECTOR_TABLE_SIZE]
add EAX, EBX
sub SP, 4
mov [DRIVE_SECTOR_TABLE_SIZE - 4], EAX

	lba2chs [DRIVE_SECTOR_TABLE_SIZE - 4], [DRIVE_PARAM_BOOT_SECTORS], [DRIVE_PARAM_BOOT_HEADS]
	
	mov Al, Ch
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 5 + 0], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 5 + 2], AX
	
	mov Al, Cl
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 5 + 6], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 5 + 8], AX
	
	mov Al, Dh
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 5 + 12], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 5 + 14], AX

WRITE_SECTOR_TABLE_LOOP:
mov BX, [DRIVE_SECTOR_TABLE_SIZE]
mov CX, [DRIVE_SECTOR_TABLE_SIZE + 2]

call INSTALL_WRITE_SECTOR
; Dec
clc
adc BX, 0xffff
adc CX, 0xffff

mov [DRIVE_SECTOR_TABLE_SIZE], BX
mov [DRIVE_SECTOR_TABLE_SIZE + 2], CX

; Draw value of sector table size to 7th line
push BX
	mov Al, Ch
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 6 + 0], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 6 + 2], AX
	
	mov Al, Cl
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 6 + 4], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 6 + 6], AX
pop BX
push BX
	mov Al, Bh
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 6 + 8], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 6 + 10], AX
pop BX
push BX
	mov Al, Bl
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 6 + 12], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 6 + 14], AX
pop BX

call COPY_SCREEN_BUFFER

; JNZ
cmp BX, 0
jne WRITE_SECTOR_TABLE_LOOP
cmp CX, 0
jne WRITE_SECTOR_TABLE_LOOP

mov CX, SECTOR_SIZE / 2
mov AX, 0
mov ES, AX
mov AX, 0xDD
mov DI, DRIVE_COPY_BUFFER
rep stosw

call INSTALL_WRITE_SECTOR
call COPY_SCREEN_BUFFER

; No real point to restore the stack if we're rebooting
; Restore stack frame
;mov SP, BP
;pop BP

jmp $

; Warm reboot
jmp 0x0FFFF:0

INSTALL_DISK_READ_ERROR:
mov BX, DISK_READ_ERR_BSTR
;call CLEAR_SCREEN_BUFFER
call DRAW_BOX

mov BX, BYTESTR
call GET_BYTE_STR
mov Bl, [BYTESTR+0]
mov Bh, 0xF5
mov [SCREEN_BUFFER+4], BX
mov Bl, [BYTESTR+1]
mov Bh, 0xF5
mov [SCREEN_BUFFER+6], BX

mov Al, Ah
mov BX, BYTESTR
call GET_BYTE_STR
mov Bl, [BYTESTR]
mov Bh, 0xF5
mov [SCREEN_BUFFER+0], BX
mov Bl, [BYTESTR+1]
mov Bh, 0xF5
mov [SCREEN_BUFFER+2], BX

call COPY_SCREEN_BUFFER
jmp $

INSTALL_DISK_WRITE_ERROR:
mov BX, DISK_WRITE_ERR_BSTR
;call CLEAR_SCREEN_BUFFER
call DRAW_BOX

mov BX, BYTESTR
call GET_BYTE_STR
mov Bl, [BYTESTR+0]
mov Bh, 0xF5
mov [SCREEN_BUFFER+4], BX
mov Bl, [BYTESTR+1]
mov Bh, 0xF5
mov [SCREEN_BUFFER+6], BX

mov Al, Ah
mov BX, BYTESTR
call GET_BYTE_STR
mov Bl, [BYTESTR]
mov Bh, 0xF5
mov [SCREEN_BUFFER+0], BX
mov Bl, [BYTESTR+1]
mov Bh, 0xF5
mov [SCREEN_BUFFER+2], BX

call COPY_SCREEN_BUFFER
jmp $

DISK_READ_ERR_BSTR:
	db 22, 2 ; Box size
	db 12, "Error reading disk :(", 0x0
DISK_WRITE_ERR_BSTR:
	db 22, 2 ; Box size
	db 12, "Error writing disk :(", 0x0
DISK_READ_BSTR:
	db 13, 2 ; Box size
	db 6, "Reading disk", 0x0
DISK_WRITE_BSTR:
	db 13, 2 ; Box size
	db 6, "Writing disk", 0x0

INSTALL_READ_SECTOR:
	pusha
	pushf
	
	;call CLEAR_SCREEN_BUFFER
	mov BX, DISK_READ_BSTR
	call DRAW_BOX
	call COPY_SCREEN_BUFFER

	lba2chs [DRIVE_PTR_BOOT], [DRIVE_PARAM_BOOT_SECTORS], [DRIVE_PARAM_BOOT_HEADS]
	
	mov Al, Ch
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 2 + 0], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 2 + 2], AX
	
	mov Al, Cl
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 2 + 6], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 2 + 8], AX
	
	mov Al, Dh
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 2 + 12], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 2 + 14], AX
	
	; Draw boot drive ptr value

	mov BX, [DRIVE_PTR_BOOT]
	mov Ah, BLACK_ON_WHITE
	mov Al, Bh
	call GET_BYTE_STR
	mov Al, [BYTESTR]
	mov [SCREEN_BUFFER+0], AX
	mov Al, [BYTESTR+1]
	mov [SCREEN_BUFFER+2], AX
	mov Al, Bl
	call GET_BYTE_STR
	mov Al, [BYTESTR]
	mov [SCREEN_BUFFER+4], AX
	mov Al, [BYTESTR+1]
	mov [SCREEN_BUFFER+6], AX
	
	call COPY_SCREEN_BUFFER
	
	mov AX, 0x0301
	mov Dl, HDD_DRIVE
	mov BX, 0
	mov ES, BX
	mov BX, DRIVE_COPY_BUFFER
	int 0x13
	
	mov AX, 0x0201
	mov Dl, [BOOT_DRIVE]
	mov BX, 0
	mov ES, BX
	mov BX, DRIVE_COPY_BUFFER
	int 0x13

	jc INSTALL_DISK_READ_ERROR
	
	mov AX, [DRIVE_PTR_BOOT]
	inc AX
	mov [DRIVE_PTR_BOOT], AX

	popf
	popa
	ret
	
INSTALL_WRITE_SECTOR:
	pusha
	pushf

	;call CLEAR_SCREEN_BUFFER
	mov BX, DISK_WRITE_BSTR
	call DRAW_BOX
	call COPY_SCREEN_BUFFER

	lba2chs [DRIVE_PTR_HDD], [DRIVE_PARAM_HDD_SECTORS], [DRIVE_PARAM_HDD_HEADS]
	
	mov Al, Ch
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 3 + 0], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 3 + 2], AX
	
	mov Al, Cl
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 3 + 6], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 3 + 8], AX
	
	mov Al, Dh
	call GET_BYTE_STR
	mov BX, [BYTESTR]
	mov Ah, 0xF0
	mov Al, Bl
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 3 + 12], AX
	mov Al, Bh
	mov [SCREEN_BUFFER + SCREEN_WIDTH * 2 * 3 + 14], AX
	
	; Draw HDD drive ptr
	mov BX, [DRIVE_PTR_HDD]
	mov Ah, BLACK_ON_WHITE
	mov Al, Bh
	call GET_BYTE_STR
	mov Al, [BYTESTR]
	mov [SCREEN_BUFFER+0+SCREEN_WIDTH*2], AX
	mov Al, [BYTESTR+1]
	mov [SCREEN_BUFFER+2+SCREEN_WIDTH*2], AX
	mov Al, Bl
	call GET_BYTE_STR
	mov Al, [BYTESTR]
	mov [SCREEN_BUFFER+4+SCREEN_WIDTH*2], AX
	mov Al, [BYTESTR+1]
	mov [SCREEN_BUFFER+6+SCREEN_WIDTH*2], AX
	
	call COPY_SCREEN_BUFFER
	
	mov AX, 0x0301
	mov Dl, HDD_DRIVE
	mov BX, 0
	mov ES, BX
	mov BX, DRIVE_COPY_BUFFER
	int 0x13

	jc INSTALL_DISK_WRITE_ERROR
	
	mov EAX, [DRIVE_PTR_HDD]
	inc EAX
	mov [DRIVE_PTR_HDD], EAX
	
	popf
	popa
	ret

START_OPTIONS:

call CLEAR_SCREEN_BUFFER
mov BX, OPTIONS_MAIN_STRUCT
call DRAW_OPTION_MENU
call COPY_SCREEN_BUFFER

jmp $

OPTIONS_MAIN_STRUCT:
	db 0 ; Item selected
	db 3 ; Number of items
	db 20, 5 ; Width, Height
	db 6, "Options", 0xD ; Offset, Title
	db 0, "Reboot", 0xD
	db 1, "No", 0xD
	db 2, "NO!!!!", 0x0

; Draw box at BX
DRAW_OPTION_MENU_BOX:
	pusha
	pushf
	; Stack frame
	mov BP, SP
	sub SP, 2
	; [BP-1] : Y
	
	;mov Al, SCREEN_HEIGHT / 2
	;mov Ah, [BX + 3]
	;sub Al, Ah
	mov Al, [BX + 3]
	mov [BP-1], Al
	
	mov AX, 0
	mov ES, AX
	
	xor CX, CX
	mov Cl, [BX + 3]
.VERTICAL_LOOP:
	push CX
	
	mov Ah, [BP-1]
	mov Al, [BX + 3]
	shr Al, 1
	add Al, SCREEN_HEIGHT / 2
	sub Al, Ah
	xor Ah, Ah
	
	xor DX, DX
	mov CX, SCREEN_WIDTH
	mul CX
	
	mov Ch, [BX + 2]
	shr Ch, 1
	mov Cl, SCREEN_WIDTH / 2
	sub Cl, Ch
	xor Ch, Ch
	add AX, CX
	
	shl AX, 1
	add AX, SCREEN_BUFFER
	mov DI, AX
	
	mov Dl, [BX + 3]
	
	mov Ah, GREY_ON_BLUE
	
	m_boxchar [BP-1], Dl, 0xC6, 0xB3, 0xC0
	mov [DI], AX
	add DI, 2
	
	m_boxchar [BP-1], Dl, 0xCD, ' ', 0xC4
	mov Ch, 0
	mov Cl, [BX + 2]
	sub CX, 2
	rep stosw
	
	m_boxchar [BP-1], Dl, 0xB5, 0xB3, 0xD9
	mov [DI], AX
	add DI, 2
	
	mov Al, [BP-1]
	dec Al
	mov [BP-1], Al
	
	pop CX
	loop .LOOP_JUMP
	jmp .END_LOOP
.LOOP_JUMP:
	jmp .VERTICAL_LOOP
.END_LOOP:
	mov Ah, [BX + 3]
	mov Al, Ah
	inc Ah
	shr Al, 1
	add Al, SCREEN_HEIGHT / 2
	sub Al, Ah
	xor Ah, Ah
	
	xor DX, DX
	mov CX, SCREEN_WIDTH
	mul CX
	
	mov Ch, [BX + 2]
	shr Ch, 1
	mov Cl, SCREEN_WIDTH / 2
	sub Cl, Ch
	xor Ch, Ch
	add AX, CX
	
	mov DI, AX
	shl DI, 1
	add DI, SCREEN_BUFFER
	
	push DI
		mov Ah, GREY_ON_BLUE
		
		mov Al, 0xB3
		mov [DI], AX
		add DI, 2
		
		xor CX, CX
		mov Cl, [BX + 2]
		sub CX, 2
		mov Al, 0
		rep stosw
		
		mov Al, 0xB3
		mov [DI], AX
	pop DI
	
	push DI
		mov Ah, GREY_ON_BLUE

		sub DI, SCREEN_WIDTH * 2
		mov Al, 0xD5
		mov [DI], AX
		add DI, 2
		
		xor CX, CX
		mov Cl, [BX + 2]
		sub CX, 2
		mov Al, 0xCD
		rep stosw
		
		push DI
		mov [DI], AX
	pop DI

	mov SP, BP
	popf
	popa
	ret

; Draw menu at BX
DRAW_OPTION_MENU:
	pusha
	pushf
	
	call DRAW_OPTION_MENU_BOX
	
	; Stack frame
	mov BP, SP
	sub SP, 2
	; [BP-1] : X
	; [BP-2] : Y
	
	mov Al, SCREEN_WIDTH / 2
	mov Ah, [BX+2]
	sub Al, Ah
	shr Ah, 1
	add Al, Ah
	mov [BP-1], Al
	
	mov Al, SCREEN_HEIGHT / 2
	mov Ah, [BX+3]
	sub Al, Ah
	shr Ah, 1
	add Al, Ah
	mov [BP-2], Al
	
	mov SI, BX
	; Go to title address
	add SI, 4
	
	xor AX, AX
	mov Al, [BP-2]
	dec Al
	xor DX, DX
	mov CX, SCREEN_WIDTH
	mul CX
	xor CX, CX
	mov Cl, [BP-1]
	add AX, CX
	mov Cl, [SI]
	add AX, CX
	
	inc SI
	
	mov DI, AX
	shl DI, 1
	add DI, SCREEN_BUFFER
	mov Ah, GREY_ON_BLUE
.TITLE_LOOP:
	mov Al, [SI]
	inc SI
	
	cmp Al, 0
	je .END
	cmp Al, 0xD
	je .OPTIONS_ITEM_LOOP
	
	mov [DI], AX
	add DI, 2
	
	jmp .TITLE_LOOP
.OPTIONS_ITEM_LOOP:
	xor AX, AX
	mov Al, [BP-2]
	inc Al
	mov [BP-2], Al
	
	xor DX, DX
	mov CX, SCREEN_WIDTH
	mul CX
	xor CX, CX
	mov Cl, [BP-1]
	inc CX
	add AX, CX

	mov DI, AX
	shl DI, 1
	add DI, SCREEN_BUFFER

	mov Al, [SI]
	mov Cl, [BX+0]
	
	inc SI
	
	mov Ah, GREY_ON_BLUE
	mov Ch, BLACK_ON_WHITE
	cmp Al, Cl
	cmove AX, CX
.OPTIONS_CHAR_LOOP:
	mov Al, [SI]
	inc SI
	
	cmp Al, 0
	je .END
	cmp Al, 0xD
	je .OPTIONS_ITEM_LOOP
	
	mov [DI], AX
	add DI, 2
	
	jmp .OPTIONS_CHAR_LOOP
.END:
	mov SP, BP
	popf
	popa
	ret

; Pad to 2 KiB
times (0x200 * 8)-($-$$) db 0

BOOTSECT_LBL:
incbin "bin\\bootsect.bin"
BOOTLOADER_LBL:
incbin "bin\\bootloader.bin"
END_LBL:

BOOTSECT_SECTOR equ (BOOTSECT_LBL - $$) / 512
BOOTLOADER_SECTOR equ BOOTSECT_SECTOR + (END_LBL - BOOTLOADER_LBL) / 512
BOOTSECT_SIZE equ 1
BOOTLOADER_SIZE equ (END_LBL - BOOTLOADER_LBL) / 512