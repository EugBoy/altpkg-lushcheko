#include <errno.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>

static int parse(const char *text, long *value)
{
    char *end;
    errno = 0;
    *value = strtol(text, &end, 10);
    return !errno && end != text && !*end;
}

static void generate(long first, long last, long step)
{
    for (long current = first; step > 0 ? current <= last : current >= last;) {
        printf("%ld\n", current);
        if ((step > 0 && current > LONG_MAX - step) ||
            (step < 0 && current < LONG_MIN - step))
            break;
        current += step;
    }
}

int main(int argc, char **argv)
{
    long first = 0, last = 0, step = 1;
    if (argc == 1) {
        printf("Usage: progression [START] END [STEP]\n");
        return 0;
    }
    if (argc > 4 || (argc >= 3 && !parse(argv[1], &first)) ||
        !parse(argv[argc == 2 ? 1 : 2], &last) ||
        (argc == 4 && !parse(argv[3], &step)) || !step) {
        fputs("Invalid progression arguments\n", stderr);
        return 2;
    }
    generate(first, last, step);
    return 0;
}
