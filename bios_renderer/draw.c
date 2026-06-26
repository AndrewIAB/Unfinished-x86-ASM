#include "draw.h"

#include <stdint.h>

static unsigned char* VGA_COLOR_BUFFER = (void*)0x0a0000;
static unsigned char* COLOR_BUFFER = (void*)0x00100000;
static int32_t* DEPTH_BUFFER = (void*)0x0010FA00;

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 200

#define MIN(X, Y) ((X) < (Y) ? (X) : (Y))
#define MAX(X, Y) ((X) > (Y) ? (X) : (Y))
#define RANGE(X, LOWER, UPPER) MIN(MAX((X), LOWER), UPPER)
#define ABS(X) ((X) >= 0 ? (X) : -(X))
#define ILERP(X, Y, T, R) ((X) + ((Y) - (X)) * T / R)
#define DIV_SAFE(X, Y) ((Y) == 0 ? (X) : (X)/(Y))
#define TRANSFORM_X(X) ((X) + SCREEN_WIDTH / 2)
#define TRANSFORM_Y(Y) (SCREEN_HEIGHT - ((Y) + SCREEN_HEIGHT / 2))

unsigned char palettize_color(unsigned char r, unsigned char g, unsigned char b);

void clear_buffers() {
	for (int i = 0; i < 320 * 200; i++) {
		COLOR_BUFFER[i] = 0;
		DEPTH_BUFFER[i] = INT32_MAX;
	}
}

void draw_buffer() {
	for (int i = 0; i < 320 * 200; i++) {
		VGA_COLOR_BUFFER[i] = COLOR_BUFFER[i];
	}
}

static void put_pixel(int x, int y, int z, int* color) {
	int i = y * SCREEN_WIDTH + x;

	if (
		z > DEPTH_BUFFER[i]         ||
		x < 0 || x >= SCREEN_WIDTH  ||
		y < 0 || y >= SCREEN_HEIGHT
		) { return; }
	
	COLOR_BUFFER[i] = palettize_color(
		RANGE(color[0], 0, 255),
		RANGE(color[1], 0, 255),
		RANGE(color[2], 0, 255));
	DEPTH_BUFFER[i] = z;
}

void draw_point(int* buffer, int scale) {
	if (buffer[2] <= 0) { return; }
	
	int x = TRANSFORM_X(buffer[0] / buffer[2]);
	int y = TRANSFORM_Y(buffer[1] / buffer[2]);
	
	if (scale <= 1) {
		put_pixel(x, y, buffer[2], &(buffer[3]));
		return;;
	}
	
	scale /= 2;
	
	for (int i = -scale; i <= scale; i++) {
		for (int j = -scale; j <= scale; j++) {
			put_pixel(x + i, y + j, buffer[2], &(buffer[3]));
		}
	}
}

void draw_line(int* p1, int* p2, int scale) {
	int dx = p2[0] - p1[0];
	int dy = p2[1] - p1[1];
	int dz = p2[2] - p1[2];
	int denom = MAX(MAX(ABS(dx), ABS(dy)), ABS(dz));
	int denom_dec = denom - 1;
	
	int xoff, yoff, zoff;
	xoff = yoff = zoff = 0;
	int buffer[] = {
		0, 0, 0, 0, 0, 0
	};
	
	for (int i = 0; i < denom; i++) {
		buffer[0] = p1[0] + xoff / denom;
		buffer[1] = p1[1] + yoff / denom;
		buffer[2] = p1[2] + zoff / denom;
		buffer[3] = ILERP(p1[3], p2[3], i, denom_dec);
		buffer[4] = ILERP(p1[4], p2[4], i, denom_dec);
		buffer[5] = ILERP(p1[5], p2[5], i, denom_dec);
		
		draw_point(buffer, scale);
		
		xoff += dx;
		yoff += dy;
		zoff += dz;
	}
}

static int tri_det(int* p1, int* p2, int* p3) {
	return (p2[1] - p3[1]) * (p1[0] - p3[0]) + (p3[0] - p2[0]) * (p1[1] - p3[1]);
}

static void lerp_tri_point(int denom, int* out, int* p1, int* p2, int* p3) {
	int a = tri_det(out, p2, p3);
	int b = tri_det(out, p3, p1);
	int c = denom - a - b;
	
	if (a > 0 || b > 0 || c > 0) { return; }
	
	out[2] = (p1[2] * a + p2[2] * b + p3[2] * c) / denom;
	out[3] = (p1[3] * a + p2[3] * b + p3[3] * c) / denom;
	out[4] = (p1[4] * a + p2[4] * b + p3[4] * c) / denom;
	out[5] = (p1[5] * a + p2[5] * b + p3[5] * c) / denom;
	
	put_pixel(out[0], out[1], out[2], &(out[3]));
}

// Test points within the triangles bounding box

void draw_triangle(int* wsp1, int* wsp2, int* wsp3) {
	int p1[] = {TRANSFORM_X(DIV_SAFE(wsp1[0], wsp1[2])), TRANSFORM_Y(DIV_SAFE(wsp1[1], wsp1[2])), wsp1[2], wsp1[3], wsp1[4], wsp1[5]};
	int p2[] = {TRANSFORM_X(DIV_SAFE(wsp2[0], wsp2[2])), TRANSFORM_Y(DIV_SAFE(wsp2[1], wsp2[2])), wsp2[2], wsp2[3], wsp2[4], wsp2[5]};
	int p3[] = {TRANSFORM_X(DIV_SAFE(wsp3[0], wsp3[2])), TRANSFORM_Y(DIV_SAFE(wsp3[1], wsp3[2])), wsp3[2], wsp3[3], wsp3[4], wsp3[5]};
	
	int min_x = MIN(MIN(p1[0], p2[0]), p3[0]);
	int min_y = MIN(MIN(p1[1], p2[1]), p3[1]);
	int max_x = MAX(MAX(p1[0], p2[0]), p3[0]);
	int max_y = MAX(MAX(p1[1], p2[1]), p3[1]);
	
	if (min_x == max_x || min_y == max_y) {
		return;
	}
	
	int point[6];
	int tri_denom_det = tri_det(p1, p2, p3);
	
	for (int x = min_x; x <= max_x; x++) {
		for (int y = min_y; y <= max_y; y++) {
			point[0] = x;
			point[1] = y;
			lerp_tri_point(tri_denom_det, point, p1, p2, p3);
		}
	}
}

