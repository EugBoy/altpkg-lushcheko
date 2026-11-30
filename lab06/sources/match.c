#define _POSIX_C_SOURCE 200809L
#include "regex-common.h"
#include <locale.h>
#include <stdint.h>
#include <string.h>
#include <sys/types.h>

int main(int argc, char **argv)
{
    int captures = argc == 3 && strcmp(argv[1], "-c") == 0;
    if (argc != 2 && !captures) {
        fprintf(stderr, "Usage: %s [-c] PATTERN\n", argv[0]);
        return 2;
    }

    setlocale(LC_ALL, "");
    regex_t regex;
    int status = regcomp(&regex, argv[argc - 1], REG_EXTENDED);
    if (status != 0)
        return report_error(status, &regex);

    size_t count = captures ? regex.re_nsub + 1 : 0;
    regmatch_t *groups = captures ? calloc(count, sizeof(*groups)) : NULL;
    if (captures && groups == NULL) {
        perror("calloc");
        regfree(&regex);
        return 2;
    }

    int result = 1;
    char *line = NULL;
    size_t capacity = 0;
    ssize_t length;
    while ((length = getline(&line, &capacity, stdin)) >= 0) {
        if (length > 0 && line[length - 1] == '\n')
            line[--length] = '\0';
        status = regexec(&regex, line, count, groups, 0);
        if (status == 0) {
            puts(line);
            for (size_t i = 1; i < count; ++i) {
                if (groups[i].rm_so < 0) {
                    printf("%zu: unmatched\n", i);
                } else {
                    regoff_t start = groups[i].rm_so, end = groups[i].rm_eo;
                    printf("%zu: %jd:%jd ", i, (intmax_t)start, (intmax_t)end);
                    fwrite(line + start, 1, (size_t)(end - start), stdout);
                    putchar('\n');
                }
            }
            result = 0;
        } else if (status != REG_NOMATCH) {
            result = report_error(status, &regex);
            break;
        }
#ifdef MEASURE_LEAK
        line = NULL;
        capacity = 0;
#endif
    }
    if (!feof(stdin) && result != 2) {
        perror("getline");
        result = 2;
    }
    free(line);
    free(groups);
    regfree(&regex);
    if (fflush(stdout) == EOF)
        return 2;
    return result;
}
