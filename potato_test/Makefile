BIN_DIR = ./bin/

.PHONY: all
all: sysboot.bin

.PHONY: run
run: all sysboot_disk.qcow2
	qemu-system-x86_64 -m 4G -hda sysboot_disk.qcow2

.PHONY: clean
clean:
	rm $(BIN_DIR)* -rf
	rm sysboot.bin -f
	rm sysboot_disk.qcow2 -f

sysboot_disk.qcow2: sysboot.bin
	qemu-img convert -f raw -O qcow2 sysboot.bin sysboot_disk.qcow2
	qemu-img resize sysboot_disk.qcow2 4G

sysboot.bin : $(BIN_DIR)boot.asmbin
	cp $^ $@

$(BIN_DIR)boot.asmbin : boot.asm bios_calls.asm $(BIN_DIR)pm_bootloader.asmbin $(BIN_DIR)pm_bootloader.inc
	nasm -f bin $< -o $@

$(BIN_DIR)pm_bootloader.inc: $(BIN_DIR)pm_bootloader.asmbin
$(BIN_DIR)pm_bootloader.asmbin: pm_bootloader.asm boot_data.asm boot_pm.asm pm_print.asm interrupt_driver.asm
	nasm -f bin $< -o $@ -l $@.lst
	./tools/lst2nasm $@.lst 0x7e00 START_32 POTAT_STRS_PTR POTAT_STRS GDT_DESCRIPTOR

#$(BIN_DIR)kernel.cbin : $(BIN_DIR)kernel.o
#ld -Ttext 0x100000 -nostdlib -static -n -gc-sections -s -o $@ $^

#$(BIN_DIR)kernel.o : kernel.c
#gcc -ffreestanding -static -c -o $@ $^
#strip $@
