#include <ctype.h>
#include <stdio.h>

/* Count letters, digits, spaces, and punctuation in a string. Testing ctype.h */

int main(void)
{
    const char* text = "aB3 !";
    int letters = 0, digits = 0, spaces = 0, punctuation = 0;

    for (int i = 0; text[i]; ++i)
    {
        int c = (unsigned char)text[i];
        letters += !!isalpha(c);
        digits += !!isdigit(c);
        spaces += !!isspace(c);
        punctuation += !!ispunct(c);
    }

    printf("letters=%d\n", letters);
    printf("digits=%d\n", digits);
    printf("spaces=%d\n", spaces);
    printf("punct=%d\n", punctuation);
    return 0;
}
