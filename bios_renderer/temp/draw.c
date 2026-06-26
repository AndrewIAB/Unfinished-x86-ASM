#include "draw.h"

#include <stdint.h>

#define SIGN(X) ((X) < 0 ? -1 : 1)
#define ABS(X) (SIGN(X) * (X))
#define MIN(X, Y) ((X) < (Y) ? (X) : (Y))
#define MAX(X, Y) ((X) > (Y) ? (X) : (Y))
#define ILERP(X, Y, T, R) ((X) + ((Y) - (X)) * (T) / (R))

static unsigned char* PIXEL_BUFFER = (void*)0x0a0000;
static unsigned char* FRAME_BUFFER = (void*)0x100001;
static int* DEPTH_BUFFER = (void*)0x110000;

static int cx = 0;
static int cy = 0;
static int cz = 0;

unsigned char palettize_color(unsigned char r, unsigned char g, unsigned char b);

void update_camera(int x, int y, int z) {
	cx = x;
	cy = y;
	cz = z;
}

void update_screen() {
	for (int i = 0; i < 320 * 200; i++) {
		PIXEL_BUFFER[i] = FRAME_BUFFER[i];
	}
}

void draw_clear(unsigned char color) {
	for (int i = 0; i < 320 * 200; i++) {
		FRAME_BUFFER[i] = color;
		DEPTH_BUFFER[i] = INT32_MAX;
	}
}

#define Z_SCALE 256

void draw_pixel(int x, int y, int z, unsigned char* color) {
	if (x >= 320 || x < 0 || y >= 200 || y < 0 || z < 0) {
		return;
	}
	
	int i = y * 320 + x;
	
	if (z > DEPTH_BUFFER[i]) {
		return;
	}
	
	DEPTH_BUFFER[i] = z;
	FRAME_BUFFER[i] = palettize_color(color[0], color[1], color[2]);
}

void draw_line(s_Pixel* p1, s_Pixel* p2, f_DrawCallback draw_pixel_callback) {
	int dx = p2->x-p1->x;
	int dy = p2->y-p1->y;
	int dz = p2->z-p1->z;
	int denom = MAX(ABS(dx), ABS(dy));
	int xoff = 0, yoff = 0, zoff=0;
	
	unsigned char color[3];
	
	for (int i = 0; i < denom; i++) {
		color[0] = ILERP((int)p1->color[0], (int)p2->color[0], i, denom-1);
		color[1] = ILERP((int)p1->color[1], (int)p2->color[1], i, denom-1);
		color[2] = ILERP((int)p1->color[2], (int)p2->color[2], i, denom-1);
		
		draw_pixel_callback(p1->x + xoff/denom, p1->y + yoff/denom, p1->z + zoff/denom, color);
		xoff += dx;
		yoff += dy;
		zoff += dz;
	}
}

static int lerp_triangle_color_z(int x, int y, unsigned char* color, s_Triangle* tri) {
	int denom = (tri->p2->y - tri->p3->y) * (tri->p1->x - tri->p3->x) + (tri->p3->x - tri->p2->x) * (tri->p1->y - tri->p3->y);
	int wv1 = ((tri->p2->y - tri->p3->y) * (x - tri->p3->x) + (tri->p3->x - tri->p2->x) * (y - tri->p3->y));
	int wv2 = ((tri->p3->y - tri->p1->y) * (x - tri->p3->x) + (tri->p1->x - tri->p3->x) * (y - tri->p3->y));
	int wv3 = 1 - wv1 - wv2;
	
	color[0] = (tri->p1->color[0] * wv1 + tri->p2->color[0] * wv2 + tri->p3->color[0] * wv3) / denom;
	color[1] = (tri->p1->color[1] * wv1 + tri->p2->color[1] * wv2 + tri->p3->color[1] * wv3) / denom;
	color[2] = (tri->p1->color[2] * wv1 + tri->p2->color[2] * wv2 + tri->p3->color[2] * wv3) / denom;
	//color[0] = color[1] = color[2] = 0xff;
	
	return (tri->p1->z * wv1 + tri->p2->z * wv2 + tri->p3->z * wv3) / denom;
}

static int get_triangle_det(int x, int y, s_Pixel* p2, s_Pixel* p3) {
	return (x - p3->x) * (p2->y - p3->y) - (p2->x - p3->x) * (y - p3->y);
}

static void draw_triangle_pixel(int x, int y, s_Triangle* tri, f_DrawCallback draw_pixel_callback) {
	unsigned char color[3];
	int z = lerp_triangle_color_z(x, y, color, tri);
	
	int d1 = get_triangle_det(x, y, tri->p1, tri->p2);
	int d2 = get_triangle_det(x, y, tri->p2, tri->p3);
	int d3 = get_triangle_det(x, y, tri->p3, tri->p1);
	
	if (!(d1 < 0 || d2 < 0 || d3 < 0) || !(d1 > 0 || d2 > 0 || d3 > 0)) {
		draw_pixel_callback(x, y, z, color);
	}
}

// Test points within the triangles bounding box
void draw_triangle(s_Triangle* tri, f_DrawCallback draw_pixel_callback) {
	if (get_triangle_det(tri->p1->x, tri->p1->y, tri->p2, tri->p3) > 0) {
		return;
	}
	
	tri->p1->z = tri->p1->wz - cz;
	tri->p2->z = tri->p2->wz - cz;
	tri->p3->z = tri->p3->wz - cz;
	
	tri->p1->x = (tri->p1->wx - 160 - cx) * Z_SCALE / (tri->p1->z + 1) + 160;
	tri->p1->y = (tri->p1->wy - 100 - cy) * Z_SCALE / (tri->p1->z + 1) + 100;
	tri->p2->x = (tri->p2->wx - 160 - cx) * Z_SCALE / (tri->p2->z + 1) + 160;
	tri->p2->y = (tri->p2->wy - 100 - cy) * Z_SCALE / (tri->p2->z + 1) + 100;
	tri->p3->x = (tri->p3->wx - 160 - cx) * Z_SCALE / (tri->p3->z + 1) + 160;
	tri->p3->y = (tri->p3->wy - 100 - cy) * Z_SCALE / (tri->p3->z + 1) + 100;
	
	int min_x = MIN(MIN(tri->p1->x, tri->p2->x), tri->p3->x);
	int min_y = MIN(MIN(tri->p1->y, tri->p2->y), tri->p3->y);
	int max_x = MAX(MAX(tri->p1->x, tri->p2->x), tri->p3->x);
	int max_y = MAX(MAX(tri->p1->y, tri->p2->y), tri->p3->y);
	
	if (min_x == max_x || min_y == max_y) {
		return;
	}
	
	min_x = MAX(min_x, 0);
	min_y = MAX(min_y, 0);
	max_x = MAX(max_x, 319);
	max_y = MAX(max_y, 199);
	
	for (int x = min_x; x <= max_x; x++) {
		for (int y = min_y; y <= max_y; y++) {
			draw_triangle_pixel(x, y, tri, draw_pixel_callback);
		}
	}
}

