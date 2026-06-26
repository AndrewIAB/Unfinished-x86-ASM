; [32] Offset
; [16] Segment Selector
; [4]  Gate Type
; [2]  DPL
%macro _IDTR 4
	DW %1                                            ; Offset 0-15
	DW %2                                            ; Segment Selector
	DB 0                                             ; Reserved
	DB (%3 & 0b1111) | ((%4 & 0b11) << 5) | (1 << 7) ; Gate type + 0 + DPL + 1
	DW 0                                             ; Offset 16-31 (set to zero since jump handlers are placed in 16-bit address space)
%endmacro

%define _INTH_SIZE (INT1_JMP - INT0_JMP)
%define _IDTGATE_TASK 0x5
%define _IDTGATE_INTR16 0x6
%define _IDTGATE_TRAP16 0x7
%define _IDTGATE_INTR32 0xe
%define _IDTGATE_TRAP32 0xf

GDT:
; NULL
DD 0
DD 0
; KERNAL DATA
DW 0xffff ; Limit 0-15
DW 0x0000 ; Base 0-15
DB 0x0000 ; Base 16-23
DB 0b10010010 ; Access byte
DB 0b11001111 ; Limit 16-19 + Flags 0-3
DB 0x00 ; Base 24-31
; KERNAL CODE
DW 0xffff
DW 0x0000
DB 0x0000
DB 0b10011010
DB 0b11001111
DB 0x00

GDT_DESCRIPTOR:
DW GDT_DESCRIPTOR-GDT-1 ; Size minus 1
DD GDT

IDT:
_IDTR IDT00_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT01_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT02_JMP, CODE_SEG, _IDTGATE_INTR32, 3
_IDTR IDT03_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT04_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT05_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT06_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT07_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT08_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT09_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT0a_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT0b_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT0c_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT0d_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT0e_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT0f_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT10_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT11_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT12_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT13_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT14_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT15_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT16_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT17_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT18_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT19_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT1a_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT1b_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT1c_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT1d_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT1e_JMP, CODE_SEG, _IDTGATE_TRAP32, 3
_IDTR IDT1f_JMP, CODE_SEG, _IDTGATE_TRAP32, 3

IDT_DESCRIPTOR:
DW IDT_DESCRIPTOR-IDT-1 ; Size minus 1
DD IDT

POTAT_STRS:
dw .POT_1
dw .POT_2
dw .POT_3
dw .POT_4
dw .POT_5
dw .POT_6
dw .POT_7
dw .POT_8
.POT_1:
db "This potato only generates 1.1 volts of electricity. I literally do not have the energy to lie to you.", 0
.POT_2:
db "I think I hear the bird! Pick me up!", 0
.POT_3:
db "Did anything happen while I was out?", 0
.POT_4:
db "Caroline... Caroline... Caroline... Why do I know this woman?", 0
.POT_5:
db "Hey, just in case this pit isn't actually bottomless, do you think maybe you could unstrap one of those long fall boots of yours and shove me into it?", 0
.POT_6:
db "So, how are you holding up? BECAUSE I'M A POTATO!", 0
.POT_7:
db "You like revenge, right? Everybody likes revenge. Well, let's go get some.", 0
.POT_8:
db "Let's get mad! If we're going to explode, let's at least explode with some dignity.", 0
POTAT_STRS_PTR:
dw 0
