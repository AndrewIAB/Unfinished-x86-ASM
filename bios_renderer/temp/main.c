#include <stdint.h>
#include "draw.h"

#define PIX(X, Y, Z, R, G, B) (s_Pixel){X, Y, Z, {R, G, B}, 0, 0, 0}
#define ILERP(X, Y, T, R) ((X) + ((Y) - (X)) * (T) / (R))

unsigned char palettize_color(unsigned char r, unsigned char g, unsigned char b);
void set_palette();

void main() {
	set_palette();
	
	s_Pixel a = PIX(320, 200, 256, 0, 0, 255);
	s_Pixel b = PIX(160, 0,   256,  0, 255, 0);
	s_Pixel c = PIX(0, 200,   256, 255, 0, 0);
	s_Triangle tri = {&a, &b, &c};
	
	for (int i = 0; i < 1024; i++) {
		update_camera(0, 0, -i);
		
		draw_clear(0xff);
		draw_triangle(&tri, draw_pixel);
		update_screen();
	}
}
