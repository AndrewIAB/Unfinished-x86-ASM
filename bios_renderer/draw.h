#pragma once

void clear_buffers();
void draw_buffer();

//void put_pixel(int x, int y, int z, int* color);
void draw_point(int* buffer, int scale);
void draw_line(int* p1, int* p2, int scale);
void draw_triangle(int* p1, int* p2, int* p3);
