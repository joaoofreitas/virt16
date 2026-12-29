/* Manipulates and searches a string, exercising ctype, string and snprintf. */
#include <ctype.h>
#include <stdio.h>
#include <string.h>

int main(void)
{
    char text[32];
    char summary[32];

    strcpy(text, "hello");
    strcat(text, " world");
    for (int i = 0; text[i]; ++i)
        text[i] = toupper((unsigned char)text[i]);

    printf("%s\n", text);
    snprintf(summary, sizeof(summary), "len=%u", (unsigned int)strlen(text));
    printf("%s\n", summary);
    char* found = strstr(text, "WORLD");
    if (found)
        printf("found=%s\n", found);
    return 0;
}
