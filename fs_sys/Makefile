.PHONY: all
all: disk.bin

.PHONY: clean
clean:
	rm bin/* -rf
	rm disk.bin -f
	rm disk.qcow2

.PHONY: run
run: disk.qcow2
	qemu-system-x86_64 -m 2G -hda disk.qcow2

disk.qcow2: disk.bin
	qemu-img convert -f raw -O qcow2 $^ $@
	qemu-img resize $@ 2G

disk.bin: disk.asm bin/boot_sector.bin bin/bootloader.bin
	nasm $< -o $@

bin/%.bin: %.asm
	nasm $^ -o $@
