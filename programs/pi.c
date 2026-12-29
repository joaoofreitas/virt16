/* Prints recursive Leibniz approximations of pi, exercising long arithmetic. */
#define VIRT16_CONSOLE_UART
#include "virt16.h"
#include <stdint.h>

void print(uint16_t n, long value)
{
    virt16_print("n=");
    virt16_print_int(n);
    virt16_print(": ");
    virt16_print_long(value / 1000000L);
    virt16_putchar('.');
    long fraction = value % 1000000L;
    for (long place = 100000L; place > 0; place /= 10L)
    {
        virt16_putchar('0' + (int)(fraction / place));
        fraction %= place;
    }
    virt16_putchar('\n');
}

long pi(uint16_t n)
{
    long current = 4000000L;
    if (n != 0)
    {
        long prev = pi(n - 1);
        long term = 4000000L / (2L * n + 1L);
        current = (n % 2 == 0) ? prev + term : prev - term;
    }
    print(n, current);
    return current;
}

int main(void)
{
    virt16_clear();
    pi(1000);
    return 0;
}
