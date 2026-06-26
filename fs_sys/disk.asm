; Layout of boot disk / hdd
; Yeah

%define BOOTLOADER_FILE_START ((BOOTLOADER_ADDR-START_DISK) / 512)
%define BOOTLOADER_START ((BOOTLOADER_BIN-START_DISK) / 512)
%define BOOTLOADER_SECTORS ((BOOTLOADER_END-BOOTLOADER_BIN) / 512)
%define KERNEL_FILE_START 0

START_DISK:
incbin "bin/boot_sector.bin"

; Free sectors range (NULL terminated since sector 0 is never free) (Note: Upper range is not guaranteed accurate to disk size because I'm lazy)
; Might not show all free sector ranges, should be polled whenever system boots OR when system runs out of free sectors in this list
DD (END_DISK-START_DISK) / 512
DD 0xffff
TIMES 512-8-8 DB 0
; Checksum
DB "FREESECT"

%include "base_file_table.asm"

BOOTLOADER_ADDR:
%include "bootloader_header.asm"
BOOTLOADER_BIN:
incbin "bin/bootloader.bin"
BOOTLOADER_END:

END_DISK:
