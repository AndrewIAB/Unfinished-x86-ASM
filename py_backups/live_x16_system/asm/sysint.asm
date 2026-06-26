[BITS 16]

PIC1_COMMAND equ 0x20
PIC1_DATA equ 0x21
PIC2_COMMAND equ 0xA0
PIC2_DATA equ 0xA1
PIC_EOI equ 0x20

ICW1_INIT equ 0x10
ICW1_ICW4 equ 0x01
ICW4_8086 equ 0x01

PIT_COMMAND equ 0x43
PIT_CHANNEL0 equ 0x40

PIT_MAX_SPEED equ 1193182
PIT_FREQUENCY equ 1000
PIT_RELOAD_VALUE equ PIT_MAX_SPEED / PIT_FREQUENCY + 1

%macro _INT_LOW_EOI 0
push AX
	mov Al, PIC_EOI
	out PIC1_COMMAND, Al
pop AX
%endmacro

%macro _INT_EOI 0
push AX
	mov Al, PIC_EOI
	out PIC2_COMMAND, Al
	out PIC1_COMMAND, Al
pop AX
%endmacro

; INT #
; OFFSET
; SECTOR
%macro _INT_SET 3
push AX
push DI
	mov DI, %1 * 4
	mov AX, %2
	mov [DI], AX
	inc DI
	inc DI
	mov AX, %3
	mov [DI], AX
pop DI
pop AX
%endmacro

%macro _IO_WAIT 0
push AX
mov Al, 0
out 0x80, Al
pop AX
%endmacro

PIT_RESET:
push AX

; Channel 0, lobyte/hibyte, rate gen
mov Al, 0b00110100
out PIT_COMMAND, Al

mov AX, PIT_RELOAD_VALUE
out PIT_CHANNEL0, Al
mov Al, Ah
out PIT_CHANNEL0, Al

pop AX
ret

INIT_INT_OS:
push AX
cli

; PIC Setup

; Init command
mov Al, ICW1_INIT | ICW1_ICW4
out PIC1_COMMAND, Al
_IO_WAIT
mov Al, ICW1_INIT | ICW1_ICW4
out PIC2_COMMAND, Al
_IO_WAIT
; PIC1 Offset
mov Al, 0
out PIC1_DATA, Al
_IO_WAIT
; PIC2 Offset
mov Al, 8
out PIC2_DATA, Al
_IO_WAIT
; 1 << CASCADE IRQ
mov Al, 1 << 2
out PIC1_DATA, Al
_IO_WAIT
; Uhhh cascade irq i think
mov Al, 2
out PIC2_DATA, Al
_IO_WAIT

; Set PIC mode to 8086
mov Al, ICW4_8086
out PIC1_DATA, Al
_IO_WAIT
mov Al, ICW4_8086
out PIC2_DATA, Al
_IO_WAIT

; Unmask interupts
mov Al, 0
out PIC1_DATA, Al
_IO_WAIT
out PIC2_DATA, Al
_IO_WAIT

_INT_SET 0x00, INT_IRQ0, 0
_INT_SET 0x20, INT_OS_EXIT, 0
_INT_SET 0x21, INT_OS_MEM, 0

; Init PIT
call PIT_RESET

sti
pop AX
ret

; PIC Timer
INT_IRQ0:
cli
push EAX

mov EAX, [.TIMER]
inc EAX
mov [.TIMER], EAX

pop EAX
sti
_INT_LOW_EOI
iret
.TIMER: dd 0

; 0x20 - Exit to terminal
INT_OS_EXIT:
; TODO
_INT_EOI
iret

; 0x21 - File/Memory functions
; AX = 0 : Allocate memory in segment ES of size CX, sets SI to address of memory. SI = 0 if failure.
; AX = 1 : Free memory located at ES:SI
; AX = 2 : Set SI to address of return value
; AX = 3 : Create file of size CX sectors on memory file table, set Dl to file index
; AX = 4 : Destroy file index Dl, must be on memory file table
; AX = 4 : Load sector BX from file index Dl
; AX = 5 : Load CX sectors starting at BX from file index Dl
INT_OS_MEM:
; TODO
_INT_EOI
iret

; 0x22 - Networking functions
; TODO