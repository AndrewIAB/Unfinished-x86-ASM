; Conventional (usable) memory (almost) guaranteed from 0x500 - 0x7FFFF
; Further memory can be detected by OS and allocated above 0x100000 (1MiB)

; Size of static OS sectors (after bootsector)
FS_OS_SIZE equ 0x4
; Size of the static file table in sectors
FS_FT_SIZE equ 0x4

; Memory FI:
; Segment : 2 bytes (0 for disk files)
; Sector  : 2 bytes
; Size    : 2 bytes
; Padding : 2 bytes

; Allocation index:
; Segment : 2 bytes : 0x0
; Sector  : 1 bytes : 0x2
; Size    : 2 bytes : 0x4
; Padding : 2 bytes : 0x6
;                   : 0x8

; 256 total file indices

; Size of file index in file table in bytes
MEM_FI_SIZE equ 8
MEM_AI_SIZE equ 8

DISK_BLOCK_SIZE equ 0x200
MEM_BLOCK_SIZE equ 0x200

DISK_OS_READ equ FS_OS_SIZE + FS_FT_SIZE - 1

MEM_OS_ADDR equ 0x0500
; Segment where OS memory ends such that [Segment:0] is the beginning of free memory
MEM_OS_END_SEGM equ DISK_BLOCK_SIZE * (FS_OS_SIZE + FS_FT_SIZE) / 0x10

; End of OS memory, rounded to nearest block
MEM_ALLOC_SEGM equ (MEM_OS_END_SEGM + 0x1FF) & (~0x1FF)
MEM_ALLOC_SIZE equ 0x400

; After memory allocation table
; Aligned to 16 bytes
MEM_STACK_SEGM equ (((MEM_ALLOC_SEGM * 16 + MEM_ALLOC_SIZE) + 0xF) & (~0xF)) / 16
MEM_STACK_ADDR equ 0xFFFE

MEM_FREE_START_SEGM equ MEM_STACK_SEGM + 0x1000

DRIVE_NUMNER_OFF equ 0
DRIVE_SECTORS_OFF equ 1
DRIVE_CYLINDERS_OFF equ 2
DRIVE_HEADS_OFF equ 3