/* Renders a rotating cube, exercising timer interrupts and double-buffered graphics. */
#include "virt16.h"

#define VRAM_0 ((volatile unsigned short*)0x3000)
#define VRAM_1 ((volatile unsigned short*)0x3400)

volatile int frame_ready;

VIRT16_ISR void timer_isr(void)
{
    frame_ready = 1;
}

/* Q7 sine for one quadrant of a 256-step turn. */
const short quarter[65] = {0,   3,   6,   9,   13,  16,  19,  22,  25,  28,  31,  34,  37,  40,  43,  46,  49,
                           52,  55,  58,  60,  63,  66,  68,  71,  74,  76,  79,  81,  84,  86,  88,  91,  93,
                           95,  97,  99,  101, 103, 105, 106, 108, 110, 111, 113, 114, 116, 117, 118, 119, 121,
                           122, 122, 123, 124, 125, 126, 126, 127, 127, 127, 128, 128, 128, 128};

short sine(int angle)
{
    int index = angle & 63;
    short value = quarter[(angle & 64) ? 64 - index : index];
    return (angle & 128) ? -value : value;
}

/* Vertices: 8 corners, 16-bit signed (Match ASM 0xFFF8 = -8) */
short vertices[8][3] = {
    {-8, -8, -8}, {8, -8, -8}, {8, 8, -8}, {-8, 8, -8}, {-8, -8, 8}, {8, -8, 8}, {8, 8, 8}, {-8, 8, 8}};

/* Edges: 12 pairs of vertex indices */
unsigned char edges[12][2] = {
    {0, 1}, {1, 2}, {2, 3}, {3, 0}, {4, 5}, {5, 6}, {6, 7}, {7, 4}, {0, 4}, {1, 5}, {2, 6}, {3, 7}};

/* Q7 Fixed-point multiply: (a * b) >> 7
   Matches your ASM .fpm7 logic exactly */
short fpm7(short a, short b)
{
    long res = (long)a * (long)b;
    return (short)(res >> 7);
}

void clear(volatile unsigned short* fb)
{
    for (int i = 0; i < 1024; i++)
        fb[i] = 0;
}

/* Plot with unsigned bounds check to handle negatives and >31 */
void plot(volatile unsigned short* fb, int x, int y)
{
    if ((unsigned int)x < 32 && (unsigned int)y < 32)
    {
        fb[(y << 5) + x] = 0x0F00;
    }
}

/* Robust Bresenham matching your ASM's flow */
void draw_line(volatile unsigned short* fb, int x0, int y0, int x1, int y1)
{
    int dx = (x1 > x0) ? (x1 - x0) : (x0 - x1);
    int dy = (y1 > y0) ? (y1 - y0) : (y0 - y1);
    int sx = (x0 < x1) ? 1 : -1;
    int sy = (y0 < y1) ? 1 : -1;
    int err = dx - dy;

    for (int i = 0; i < 64; i++)
    { // Safety limit for 32x32 screen
        plot(fb, x0, y0);
        if (x0 == x1 && y0 == y1)
            break;

        int e2 = err + err;
        if (e2 > -dy)
        {
            err -= dy;
            x0 += sx;
        }
        if (e2 < dx)
        {
            err += dx;
            y0 += sy;
        }
    }
}

int main(void)
{
    int ay = 0;
    int ax = 0;
    short proj[8][2];
    volatile unsigned short* back = VRAM_1;

    virt16_set_tvec(timer_isr);
    virt16_set_tper(0x3000);
    virt16_ei();

    while (1)
    {
        while (!frame_ready)
        {
        }
        frame_ready = 0;

        clear(back);

        short sY = sine(ay);
        short cY = sine(ay + 64);
        short sX = sine(ax);
        short cX = sine(ax + 64);

        for (int i = 0; i < 8; i++)
        {
            short x = vertices[i][0];
            short y = vertices[i][1];
            short z = vertices[i][2];

            // Y Rotation
            short x1 = fpm7(x, cY) + fpm7(z, sY);
            short z1 = fpm7(z, cY) - fpm7(x, sY);

            // X Rotation
            short y2 = fpm7(y, cX) - fpm7(z1, sX);

            // Projection: Center 16,16
            proj[i][0] = 16 + x1;
            proj[i][1] = 16 - y2;
        }

        for (int i = 0; i < 12; i++)
        {
            draw_line(back, proj[edges[i][0]][0], proj[edges[i][0]][1], proj[edges[i][1]][0], proj[edges[i][1]][1]);
        }

        // Swap and Display
        VIRT16_DISP = (unsigned short)back;
        if (back == VRAM_1)
            back = VRAM_0;
        else
            back = VRAM_1;

        ay = (ay + 3) & 0xFF;
        ax = (ax + 1) & 0xFF;
    }
}
