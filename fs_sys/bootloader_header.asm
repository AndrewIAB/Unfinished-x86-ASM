BOOTLOADER_HEADER:
db "bootloader.sys", 0
TIMES 64 - ($-BOOTLOADER_HEADER) DB 0

dw BOOTLOADER_SECTORS
dd BOOTLOADER_START

; Type/Access
; Doesn't actually matter in the bootup sequence, just usefull for displaying file in system.
; Read (0) Write (0) Executable (0) 00000
db 0b00010000
; Memory Address
dd 0x8000
; Ascii Date (MMDDYY)
db "061625"
; Revision Number
dd 0

; Group
.GROUP:
db "system", 0
TIMES 32 - ($-BOOTLOADER_HEADER.GROUP) DB 0

; Description
db "System bootloader - Combined 16-bit and 32-bit initializing code", 0
TIMES 508 - ($-BOOTLOADER_HEADER) DB 0

; Checksum
db "DESC"
