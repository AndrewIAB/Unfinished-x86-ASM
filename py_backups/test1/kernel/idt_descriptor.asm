db 0x69

IDT:
; 0
IDT.div_zero:
	; Offset 0-15
	dw INT_00
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 1
IDT.debug:
	; Offset 0-15
	dw INT_01
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 2
IDT.non_maskable:
	; Offset 0-15
	dw INT_02
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 3
IDT.breakpoint:
	; Offset 0-15
	dw INT_03
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 4
IDT.overflow:
	; Offset 0-15
	dw INT_04
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 5
IDT.bound_range_exceeded:
	; Offset 0-15
	dw INT_05
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 6
IDT.undef_opcode:
	; Offset 0-15
	dw INT_06
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 7
IDT.no_math_coprocessor:
	; Offset 0-15
	dw INT_07
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 8
IDT.double_fault:
	; Offset 0-15
	dw INT_08
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 9
IDT.coprocessor_seg_overrun:
	; Offset 0-15
	dw INT_09
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; A
IDT.invalid_tss:
	; Offset 0-15
	dw INT_0A
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; B
IDT.seg_not_present:
	; Offset 0-15
	dw INT_0B
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; C
IDT.stack_seg_fault:
	; Offset 0-15
	dw INT_0C
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; D
IDT.general_protection:
	; Offset 0-15
	dw INT_0D
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; E
IDT.page_fault:
	; Offset 0-15
	dw INT_0E
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; F
IDT.reserved_1:
	; Offset 0-15
	dw INT_0F
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 10
IDT.floating_point_error:
	; Offset 0-15
	dw INT_10
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 11
IDT.alignment_check:
	; Offset 0-15
	dw INT_11
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 12
IDT.machine_check:
	; Offset 0-15
	dw INT_12
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 13
IDT.simd_floating_point_exception:
	; Offset 0-15
	dw INT_13
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 14
IDT.virtualization_exception:
	; Offset 0-15
	dw INT_14
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 15
IDT.control_protection_exception:
	; Offset 0-15
	dw INT_15
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 16
IDT.reserved_2:
	; Offset 0-15
	dw INT_16
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 17
IDT.reserved_3:
	; Offset 0-15
	dw INT_17
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 18
IDT.reserved_4:
	; Offset 0-15
	dw INT_18
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 19
IDT.reserved_5:
	; Offset 0-15
	dw INT_19
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 1A
IDT.reserved_6:
	; Offset 0-15
	dw INT_1A
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 1B
IDT.reserved_7:
	; Offset 0-15
	dw INT_1B
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 1C
IDT.reserved_8:
	; Offset 0-15
	dw INT_1C
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 1D
IDT.reserved_9:
	; Offset 0-15
	dw INT_1D
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 1E
IDT.reserved_10:
	; Offset 0-15
	dw INT_1E
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0
; 1F
IDT.reserved_11:
	; Offset 0-15
	dw INT_1F
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001111
	; Offset 16-31
	dw 0x0

; Hardware interrupts here

; 20
IDT.timer:
	; Offset 0-15
	dw INT_20
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 21
IDT.keyboard:
	; Offset 0-15
	dw INT_21
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 22
IDT.cascade:
	; Offset 0-15
	dw INT_22
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 23
IDT.com2:
	; Offset 0-15
	dw INT_23
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 24
IDT.com1:
	; Offset 0-15
	dw INT_24
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 25
IDT.lpt2:
	; Offset 0-15
	dw INT_25
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 26
IDT.floppy_disk:
	; Offset 0-15
	dw INT_26
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 27
IDT.lpt1:
	; Offset 0-15
	dw INT_27
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 28
IDT.cmos_clock:
	; Offset 0-15
	dw INT_28
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 29
IDT.free1:
	; Offset 0-15
	dw INT_29
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 2A
IDT.free2:
	; Offset 0-15
	dw INT_2A
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 2B
IDT.free3:
	; Offset 0-15
	dw INT_2B
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 2C
IDT.ps2_mouse:
	; Offset 0-15
	dw INT_2C
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 2D
IDT.fpu:
	; Offset 0-15
	dw INT_2D
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 2E
IDT.primary_ata_disk:
	; Offset 0-15
	dw INT_2E
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0
; 2F
IDT.secondary_ata_disk:
	; Offset 0-15
	dw INT_2F
	; Segment Selector
	dw CODE_SEG
	; Reserved byte
	db 0x0
	; Present bit (P), CPU Priviilege (DPL), 0 bit, Gate type
	db 0b10001110
	; Offset 16-31
	dw 0x0

; OS interrupts here (System Calls)

IDT.end:

IDT.descriptor:
	; Size
	dw IDT.end - IDT
	; Offset
	dd IDT