#include "draw.h"

void set_palette();

void main() {
	set_palette();
	
	int buffer[] = {
		0, -50, 2, 255, 0, 0,
		160, -50, 1, 0, 0, 255,
		160, 50, 1, 0, 255, 0,
		0, 50, 2, 0, 0, 0,
	};
	
	int indices[] = {
		0, 1, 2,
		0, 2, 3
	};
	
	clear_buffers();
	for (int i = 0; i < 6; i+=3) {
		int i1 = indices[i+0];
		int i2 = indices[i+1];
		int i3 = indices[i+2];
		draw_triangle(&(buffer[i1*6]), &(buffer[i2*6]), &(buffer[i3*6]));
	}
	draw_buffer();
}
