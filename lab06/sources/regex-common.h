#ifndef RDSU_REGEX_COMMON_H
#define RDSU_REGEX_COMMON_H
#include <regex.h>
#include <stdio.h>
#include <stdlib.h>

static int report_error(int status, const regex_t *regex)
{
    size_t length = regerror(status, regex, NULL, 0);
    char *message = malloc(length);
    if (message != NULL) {
        regerror(status, regex, message, length);
        fprintf(stderr, "%s\n", message);
        free(message);
    } else {
        fputs("Cannot allocate diagnostic buffer\n", stderr);
    }
    return 2;
}
#endif
