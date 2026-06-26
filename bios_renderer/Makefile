CC=i686-linux-gnu-gcc
LD=i686-linux-gnu-ld

.PHONY: all
all: bin/boot
	cp bin/boot boot.bin

.PHONY: clean
clean:
	rm bin/* -rf

.PHONY: run
run: all
	qemu-system-x86_64 -m 128M -hda bin/boot

bin/boot: boot.asm bin/start
	nasm $< -o $@

bin/start: start.asm idt.asm idt_jmp.asm interrupt_calls.asm interrupt_driver.asm bin/main
	nasm $< -o $@

bin/main: bin/main.o bin/draw.o bin/palettize.o
	$(LD) --oformat=binary -T script.ld $^ -o $@

bin/draw.o: draw.h

bin/%.o: %.c
	$(CC) -ffreestanding -nostdlib -std=gnu99 -fno-pie -Wall -Wextra -O1 -s -c $< -o $@
