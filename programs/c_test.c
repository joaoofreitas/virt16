/* c_test.c — C compiler self-test. One console row per feature.
   main returns 0 (in R0) when every row passes. */

#include <stdarg.h>
#define VIRT16_CONSOLE_UART
#include "virt16.h"

static int failures;

static void report(const char *label, int ok) {
    virt16_print(label);
    virt16_print(ok ? " : PASS\n" : " : FAIL\n");
    failures += !ok;
}

static int fib(int n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }

struct point { int x; long y; };

static struct point shift(struct point p, int dx, long dy) {
    p.x += dx;
    p.y += dy;
    return p;
}

static int twice(int x) { return x * 2; }
static int negate(int x) { return -x; }
static int (*ops[])(int) = {twice, negate};

static long sum(int n, ...) {
    va_list ap;
    va_start(ap, n);
    long total = 0;
    for (int i = 0; i < n; i++)
        total += va_arg(ap, long);
    va_end(ap);
    return total;
}

static int classify(int c) {
    switch (c) {
    case '0' ... '9': return 1;
    case 'a' ... 'z': return 2;
    case -1: return 3;
    default: return 0;
    }
}

static volatile int ticks;

VIRT16_ISR void on_timer(void) {
    ++ticks;
}

int main(void) {
    virt16_clear();

    int a = -123, b = 10;
    unsigned u = 65530U;
    report("INT MATH", a / b == -12 && a % b == -3 && a * b == -1230 &&
                       a >> 3 == -16 && u + 7 == 1 && u / 13 == 5040);

    long n = -200003L;
    report("LONG MTH", 1000L * 200 == 200000L && 30000L + 40000 == 70000L &&
                       n / 61 == -3278L && n % 61 == -45L && (n >> 16) == -4L &&
                       0xfedcba98UL / 70001UL == 61083UL);

    report("COMPARE ", a < 0 && (unsigned)a > 0U && -1L < 0L && 0xffffffffUL > 0UL &&
                      !(n > 0) && (u > 32768U));

    struct point p = shift((struct point){10, 65535L}, 3, 70000L);
    report("STRUCTS ", p.x == 13 && p.y == 135535L);

    int arr[5] = {1, 2, 3, 4, 5};
    int *q = arr + 4;
    report("POINTERS", q - arr == 4 && q[-2] == 3 && ops[1](ops[0](21)) == -42);

    report("RECURSE ", fib(10) == 55);

    report("VARARGS ", sum(4, 1L, 70000L, -2L, 65536L) == 135535L);

    struct { unsigned lo : 3; int mid : 5; unsigned hi : 8; } bits = {6, -7, 205};
    bits.mid = -16;
    report("BITFIELD", bits.lo == 6 && bits.mid == -16 && bits.hi == 205);

    report("SWITCH  ", classify('5') == 1 && classify('q') == 2 &&
                     classify(-1) == 3 && classify('!') == 0);

    char s[] = "Hi\x1234";
    report("STRINGS ", sizeof(s) == 4 && s[0] == 'H' && s[2] == 0x1234 && !s[3]);

    int before = a * b;
    virt16_set_tvec(on_timer);
    virt16_set_tper(500);
    virt16_ei();
    while (ticks < 3) {}
    virt16_di();
    virt16_set_tper(0);
    report("TIMER   ", ticks >= 3 && a * b == before);

    return failures;
}
