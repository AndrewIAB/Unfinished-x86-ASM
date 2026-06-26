[BITS 32]

EXCEP_PANIC_NOERR_HANDLER:
mov ESI, EAX
pop EAX
shl ESI, 2
add ESI, EXCEP_STRINGS
mov ESI, [ESI]

mov BX, 12*80 + 40

call PM_PRINT_STRING
jmp $

EXCEP_PANIC_ERR_HANDLER:
jmp $

EXCEP_RESERVED:
iret

EXCEP_STRINGS:
DD .S0
DD .S1
DD .S2
DD .S3
DD .S4
DD .S5
DD .S6
DD .S7
DD .S8
DD .S9
DD .S10
DD .S11
DD .S12
DD .S13
DD .S14
DD 0
DD .S16
DD .S17
DD .S18
DD .S19
DD .S20
DD .S21
DD 0
DD 0
DD 0
DD 0
DD 0
DD 0
DD 0
DD 0
DD 0
DD 0

.S0:
db "Divide Error", 0
.S1:
db "Debug Exception", 0
.S2:
db "NMI Interrupt", 0
.S3:
db "Breakpoint", 0
.S4:
db "Overflow", 0
.S5:
db "BOUND Range Exceeded", 0
.S6:
db "Invalid Opcode", 0
.S7:
db "Device Not Available (No Math Coprocessor)", 0
.S8:
db "Double Fault", 0
.S9:
db "Coprocessor Segment Overrun", 0
.S10:
db "Invalid TSS", 0
.S11:
db "Segment Not Present", 0
.S12:
db "Stack-Segment Fault", 0
.S13:
db "General Protection", 0
.S14:
db "Page Fault", 0
.S16:
db "x87 FPU Floating-Point Error (Math Fault)", 0
.S17:
db "Alignment Check", 0
.S18:
db "Machine Check", 0
.S19:
db "SIMD Floating-Point Exception", 0
.S20:
db "Virtualization Exception", 0
.S21:
db "Control Protection Exception", 0
