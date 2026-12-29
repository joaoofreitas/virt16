/* Demonstrates malloc, realloc, calloc and free with allocation failure checks. */
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int* values = malloc(3 * sizeof(*values));
    if (!values)
        return 1;
    values[0] = 10;
    values[1] = 20;
    values[2] = 30;

    int* larger = realloc(values, 5 * sizeof(*values));
    if (!larger)
    {
        free(values);
        return 2;
    }
    values = larger;
    values[3] = 40;
    values[4] = 50;

    int* zeroed = calloc(4, sizeof(*zeroed));
    if (!zeroed)
    {
        free(values);
        return 3;
    }

    printf("vals=%d,%d\n", values[0], values[4]);
    printf("zero=%d\n", zeroed[0]);
    free(zeroed);
    free(values);
    return 0;
}
