#define VIRT16_CONSOLE_UART
#include "virt16.h"

int fib(int n) {
    if (n <= 1)
        return n;
    return fib(n - 1) + fib(n - 2);
}

int main() {
    virt16_clear();
    virt16_print("Hello from C!");
    virt16_putchar('\n');
    virt16_print("fib(10) = ");
    virt16_print_int(fib(10));
    return 0;
}
