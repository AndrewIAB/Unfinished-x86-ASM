; Each file table sector can hold 125 files
BASE_FILE_TABLE:
; 3rd sector/start of bootloader
DD BOOTLOADER_FILE_START
; Start of kernel
DD KERNEL_FILE_START

; Sector 0 is NULL
; Using LBA addressing so 0 is actually the bootloader
TIMES (512-12) - ($-BASE_FILE_TABLE) DB 0

db "FTSECTOR" ; Checksum
dd 0x0 ; Next file table
