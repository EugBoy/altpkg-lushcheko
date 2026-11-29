#include <stdio.h>
#include "lines.h"

int main(int argc, char **argv)
{
    if (argc < 2) {
        emit_help();
        return 1;
    }
    line_number = 0;
    puts("BEGIN");
    for (int index = 1; index < argc; ++index)
        emit_line(argv[index]);
    puts("END");
    return 0;
}
