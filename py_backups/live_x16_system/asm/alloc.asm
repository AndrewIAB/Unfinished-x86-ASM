[BITS 16]

; Allocation Header:
;	Block size          : 2 : 00
;	Start of next block : 2 : 02
;	Block flags         : 1 : 04
;   Driver ID           : 1 : 06
;	                        : 10

; Block flags:
;	0 - In use
;	1 - Program block
;   2 - Driver block

; Blocks are always 16-byte aligned, due to their use of segments as pointers.
; 	This also aligns them with the cache lines I believe.

; If unused block fits exactly new memory, set unused block to used.
; If unused block fits new memory + rem,
; 	overwrite block header with new block header and place remainder header after offset.

; Allocate memory on in free memory, set AX to segment pointer. Set AX to null on error.
ALLOC_CREATE:
