#include <stdint.h>

static inline void outb(uint16_t port, uint8_t val) {
    __asm__ volatile ( "outb %b0, %w1" : : "a"(val), "Nd"(port) : "memory");
    /* There's an outb %al, $imm8 encoding, for compile-time constant port numbers that fit in 8b. (N constraint).
     * Wider immediate constants would be truncated at assemble-time (e.g. "i" constraint).
     * The  outb  %al, %dx  encoding is the only option for all other cases.
     * %1 expands to %dx because  port  is a uint16_t.  %w1 could be used if we had the port number a wider C type */
}

static void set_palette_color(uint8_t color, uint8_t r, uint8_t g, uint8_t b) {
	outb(0x3C8, color);
	outb(0x3C9, r);
	outb(0x3C9, g);
	outb(0x3C9, b);
}

// RGB332
void set_palette() {
	for (int r = 0; r < 8; r++) {
		for (int g = 0; g < 8; g++) {
			for (int b = 0; b < 4; b++) {
				uint8_t color = r | (g << 3) | (b << 6);
				set_palette_color(color, 63*r/7, 63*g/7, 63*b/3);
			}
		}
	}
}

unsigned char palettize_color(unsigned char r, unsigned char g, unsigned char b) {
	return (r >> 5) | ((g >> 5) << 3) | ((b >> 6) << 6);
}

