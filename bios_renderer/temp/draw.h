#pragma once

typedef struct {
	int wx, wy, wz;
	unsigned char color[3];
	int x, y, z;
} s_Pixel;

typedef struct {
	s_Pixel* p1;
	s_Pixel* p2;
	s_Pixel* p3;
} s_Triangle;

typedef void (*f_DrawCallback)(int, int, int, unsigned char*);

void update_camera(int x, int y, int z);
void update_screen();
void draw_clear(unsigned char color);
void draw_pixel(int x, int y, int z, unsigned char* color);
void draw_line(s_Pixel* p1, s_Pixel* p2, f_DrawCallback draw_pixel_callback);
void draw_triangle(s_Triangle* tri, f_DrawCallback draw_pixel_callback);
