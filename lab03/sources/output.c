#include <stdio.h>
#include "lines.h"

void emit_line(const char *argument)
{
    printf("%u: %s\n", ++line_number, argument);
}

void emit_help(void)
{
    fprintf(stderr, "Line printer %s\nUsage: PROGRAM ARG...\n", RDSU_LINES_VERSION);
}
