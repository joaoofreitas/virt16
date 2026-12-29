/* Demonstrates printf with integer, long, string and character formats. */
#include <stdio.h>

int main(void)
{
    virt16_clear();
    printf("int=%d\n", -123);
    printf("uint=%u\n", 65535U);
    printf("hex=%04X\n", 48879U);
    printf("oct=%o\n", 511U);
    printf("long=%ld\n", -123456L);
    printf("str=%8.3s\n", "Virt16");
    printf("char=%c %%\n", 'A');
    return 0;
}
