#define VIRT16_CONSOLE_UART
#include <virt16.h>

/* Compile with -mvirt16b-m to use hardware multiplication. */
#define DISPLAY (*(volatile unsigned int*)0xFF00)
#define INPUT_DATA (*(volatile unsigned int*)0xFF05)
#define INPUT_STATUS (*(volatile unsigned int*)0xFF06)
#define BUFFER_0 ((volatile unsigned int*)0x3800)
#define BUFFER_1 ((volatile unsigned int*)0x3C00)

/* Q10 coordinates; each display color is 0xRGB0. */
static const unsigned int colors[16] = {0x0130,
                                        0x0250,
                                        0x0370,
                                        0x0490,
                                        0x05B0,
                                        0x07D0,
                                        0x0AF0,
                                        0x0DF0,
                                        0x3FF0,
                                        0x8FF0,
                                        0xFFF0,
                                        0xFE90,
                                        0xFC40,
                                        0xF800,
                                        0xC300,
                                        0x7000};

static unsigned int pixel(int cr, int ci)
{
    int zr = 0;
    int zi = 0;
    for (int n = 0; n < 32; ++n)
    {
        long rr = (long)zr * zr;
        long ii = (long)zi * zi;
        if (rr + ii > 4194304L)
        {
            virt16_print("calculated color: ");
            virt16_print_int(colors[n & 15]);
            virt16_putchar('\n');
            return colors[n & 15];
        }
        zi = (int)(((long)zr * zi) >> 9) + ci;
        zr = (int)((rr - ii) >> 10) + cr;
    }
    return 0;
}

int main(void)
{
    int center_x = -512;
    int center_y = 0;
    int step = 128;
    volatile unsigned int* back = BUFFER_1;

    for (;;)
    {
        int y;
        for (y = 0; y < 32; ++y)
        {
            int ci = center_y + (y - 16) * step;
            for (int x = 0; x < 32; ++x)
                back[y * 32 + x] = pixel(center_x + (x - 16) * step, ci);
            if (INPUT_STATUS & 1)
                break;
        }
        if (y == 32)
        {
            DISPLAY = (unsigned int)back;
            back = back == BUFFER_1 ? BUFFER_0 : BUFFER_1;
        }

        while (!(INPUT_STATUS & 1))
        {
        }
        unsigned int key = INPUT_DATA;
        int move = step * 4;
        if (key == 2 && center_y >= -4096 + move)
            center_y -= move;
        else if (key == 8 && center_y <= 4096 - move)
            center_y += move;
        else if (key == 4 && center_x >= -4096 + move)
            center_x -= move;
        else if (key == 6 && center_x <= 4096 - move)
            center_x += move;
        else if (key == 5 && step > 1)
            step >>= 1;
        else if (key == 0 && step < 128)
            step <<= 1;
        else if (key == 15)
        {
            center_x = -512;
            center_y = 0;
            step = 128;
        }
    }
}
