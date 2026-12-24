/* long_demo.c — tests 32-bit long arithmetic on Virt16.
   Compile:  chibicc long_demo.c -o long_demo.asm
   Assemble: python3 assembler/assemble.py long_demo.asm */

#define VIRT16_CONSOLE_UART
#include "virt16.h"

int main(void) {
    virt16_clear();

    /* mul: 1000 * 200 = 200000 */
    virt16_print("1000*200=");
    virt16_print_long((long)1000 * (long)200);
    virt16_putchar('\n');

    /* add with carry into hi word: 30000 + 40000 = 70000 */
    virt16_print("30k+40k=");
    virt16_print_long((long)30000 + (long)40000);
    virt16_putchar('\n');

    /* sub: 0 - 1 = -1 */
    virt16_print("0-1=");
    virt16_print_long((long)0 - (long)1);
    virt16_putchar('\n');

    /* signed compare: -1 < 0 must be true */
    if ((long)0 - (long)1 < (long)0)
        virt16_print("neg<0 OK\n");
    else
        virt16_print("neg<0 FAIL\n");

    /* large value: 65536 = 0x00010000 */
    virt16_print("65536=");
    virt16_print_long((long)256 * (long)256);
    virt16_putchar('\n');

    virt16_print("done\n");
    return 0;
}
