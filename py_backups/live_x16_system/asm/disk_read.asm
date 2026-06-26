[BITS 16]

; Read sectors AX to ES:BX from drive described at SI, head Dh, cylinder Ch and sector Cl
READ_SECTORS:
pushf

; Allocate for:
; [BP - 2] : 2 : Output pointer (no segment)
; [BP - 4] : 2 : Sectors to read
; [BP - 5] : 1 : Head number
; [BP - 6] : 1 : Cylinder number
; [BP - 7] : 1 : Sector number
push BP
mov BP, SP
sub SP, 8

mov [BP - 2], BX
mov [BP - 4], AX
mov [BP - 5], Dh
mov [BP - 6], Ch
and Cl, 0b00111111
mov [BP - 7], Cl

; Test if sectors to read are less than or equal to the remaining sectors in the selected track
; Remainder in track = Sectors per track - (current sector - 1)
xor AX, AX
mov Al, [SI + DRIVE_SECTORS_OFF] ; Sectors per track
xor BX, BX
mov Bl, [BP - 7] ; Current sector number
dec BX ; Move onto [0, n-1] range instead of [1, n]
sub AX, BX

; Test if theres enough sectors left in track to not read over track bounds
mov BX, [BP - 4]
cmp BX, AX
jle .SHORT_READ

; Read remainder of this track
; Al already is track rem
call .READ_SECTORS

.READ_LOOP:

mov AX, [BP - 4] ; Sectors to read
xor BX, BX
mov Bl, [SI + DRIVE_SECTORS_OFF] ; Sectors per track
cmp AX, BX
jl .SHORT_READ

mov Al, [SI + DRIVE_SECTORS_OFF]
call .READ_SECTORS
jmp .READ_LOOP

; Sectors left to read fits into remainder of current track
.SHORT_READ:
mov AX, [BP - 4]
call .READ_SECTORS

leave

popf
ret

; Read Al # of sectors and increment pointer, go to next track and decrement counter
.READ_SECTORS:

mov Ah, 0x02
mov Dh, [BP - 5] ; Head
mov Ch, [BP - 6] ; Cylinder
mov Cl, [BP - 7] ; Sector
mov Dl, [SI] ; Drive

xor BX, BX
mov ES, BX
mov BX, [BP - 2] ; Output buffer

push AX
push BX
	; AX = number of sectors to read
	mov Ah, 0
	; Decrement sectors to read
	mov BX, [BP - 4]
	sub BX, AX
	mov [BP - 4], BX
	; Increment mem pointer
	shl AX, 9
	mov BX, [BP - 2]
	add BX, AX
	mov [BP - 2], BX

	xor AX, AX
	xor BX, BX
	; Set to first sector
	mov Al, 1
	mov [BP - 7], Al
	
	; Next head
	mov Al, [BP - 5]
	inc Al
	
	mov Bl, [SI + DRIVE_HEADS_OFF]
	cmp AX, BX
	je ._INC_NEXT_CYLINDER
	
	; Update head
	mov [BP - 5], Al
	
	jmp ._INC_END
	
._INC_NEXT_CYLINDER:
	mov Al, 0
	mov [BP - 5], Al
	
	; Increment cylinder
	mov Al, [BP - 6]
	inc Al
	mov [BP - 6], Al

._INC_END:
pop BX
pop AX

clc
int 0x13

jc .READ_ERROR
ret

.READ_ERROR:
mov SI, .ERROR_MESSAGE
call TTY_PRINT
jmp $
.ERROR_MESSAGE: db "Error reading!", 0