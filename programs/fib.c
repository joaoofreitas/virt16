#define VIRT16_CONSOLE_UART
#include "virt16.h"

int fib(int n)
{
    if (n <= 1)
        return n;
    return fib(n - 1) + fib(n - 2);
}

static volatile int timer_tick;

VIRT16_ISR void timer_isr(void)
{
    timer_tick = 1;
}

int main(void)
{
    virt16_set_tvec(timer_isr);
    virt16_set_tper(0xff00);
    virt16_ei();

    virt16_clear();
    virt16_print("Welcome to Virt16\n");

    for (int i = 0; i <= 16; i++)
    {
        virt16_print("fib(");
        virt16_print_int(i);
        virt16_print(") = ");
        virt16_print_int(fib(i));
        virt16_putchar('\n');
        if (i == 16)
        {
            i = -1;
            virt16_clear();
            virt16_print("WAIT FOR TIMER\n");
            timer_tick = 0;
            while (timer_tick == 0)
            {
            }
            virt16_clear();
            virt16_print("** TIMER FIRED **\n");
        }
    }
    return 0;
}
