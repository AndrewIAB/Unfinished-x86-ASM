[BITS 32]

%define PIC1_COMMAND 0x20
%define PIC2_COMMAND 0xa0
%define PIC1_DATA    0x21
%define PIC2_DATA    0xa1

%define PIC1_OFFSET 0x20
%define PIC2_OFFSET 0x28

%define ICW1_ICW4       0x01 ; Indicates that ICW4 will be present
%define ICW1_SINGLE     0x02 ; Single (cascade) mode
%define ICW1_INTERVAL4  0x04 ; Call address interval 4 (8)
%define ICW1_LEVEL      0x08 ; Level triggered (edge) mode
%define ICW1_INIT       0x10 ; Initialization - required!

%define ICW4_8086       0x01 ; 8086/88 (MCS-80/85) mode
%define ICW4_AUTO       0x02 ; Auto (normal) EOI
%define ICW4_BUF_SLAVE  0x08 ; Buffered mode/slave
%define ICW4_BUF_MASTER 0x0C ; Buffered mode/master
%define ICW4_SFNM       0x10 ; Special fully nested (not)

%macro _IO_WAIT 0
	mov Al, 0
	out 0x80, Al
%endmacro

%macro _OUTB 2
	mov Al, %2
	out %1, Al
%endmacro


; When IRQ comes from slave PIC (PIC2), send EOI to PIC2, PIC1. Otherwise, just send to PIC1

; Remap IRQs to 0x20-0x2f (range after intel exception interrupts)
; Taken from OSDev :3
INTDRIVER_PIC_INIT:
pusha
pushf

_OUTB PIC1_COMMAND, ICW1_INIT | ICW1_ICW4 ; starts the initialization sequence (in cascade mode)
_IO_WAIT
_OUTB PIC2_COMMAND, ICW1_INIT | ICW1_ICW4
_IO_WAIT
_OUTB PIC1_DATA, PIC1_OFFSET              ; ICW2: Master PIC vector offset
_IO_WAIT
_OUTB PIC2_DATA, PIC2_OFFSET              ; ICW2: Slave PIC vector offset
_IO_WAIT
_OUTB PIC1_DATA, 4                        ; ICW3: tell Master PIC that there is a slave PIC at IRQ2 (0000 0100)
_IO_WAIT
_OUTB PIC2_DATA, 2                        ; ICW3: tell Slave PIC its cascade identity (0000 0010)
_IO_WAIT

_OUTB PIC1_DATA, ICW4_8086                ; ICW4: have the PICs use 8086 mode (and not 8080 mode)
_IO_WAIT
_OUTB PIC2_DATA, ICW4_8086
_IO_WAIT

; Unmask both PICs.
_OUTB PIC1_DATA, 0
_OUTB PIC2_DATA, 0

popf
popa
ret
