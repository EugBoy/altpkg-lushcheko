#include "regex-common.h"
#include <locale.h>

static int validate(const char *replacement, size_t groups)
{
    for (const char *p = replacement; *p; ++p) {
        if (*p != '\\' || !p[1])
            continue;
        ++p;
        if (*p >= '1' && *p <= '9' && (size_t)(*p - '0') > groups) {
            fprintf(stderr, "Invalid backreference: \\%c\n", *p);
            return 0;
        }
    }
    return 1;
}

static void group(const char *line, regmatch_t span)
{
    if (span.rm_so >= 0)
        fwrite(line + span.rm_so, 1, (size_t)(span.rm_eo - span.rm_so), stdout);
}

int main(int argc, char **argv)
{
    if (argc != 4) {
        fprintf(stderr, "Usage: %s PATTERN REPLACEMENT TEXT\n", argv[0]);
        return 2;
    }
    setlocale(LC_ALL, "");
    regex_t regex;
    int status = regcomp(&regex, argv[1], REG_EXTENDED);
    if (status != 0)
        return report_error(status, &regex);
    if (!validate(argv[2], regex.re_nsub)) {
        regfree(&regex);
        return 2;
    }

    regmatch_t match[10];
    const char *line = argv[3];
    status = regexec(&regex, line, 10, match, 0);
    if (status == REG_NOMATCH) {
        puts(line);
    } else if (status != 0) {
        int result = report_error(status, &regex);
        regfree(&regex);
        return result;
    } else {
        fwrite(line, 1, (size_t)match[0].rm_so, stdout);
        for (const char *p = argv[2]; *p; ++p) {
            if (*p == '\\' && p[1]) {
                ++p;
                if (*p >= '1' && *p <= '9')
                    group(line, match[*p - '0']);
                else
                    putchar(*p);
            } else if (*p == '&') {
                group(line, match[0]);
            } else {
                putchar(*p);
            }
        }
        puts(line + match[0].rm_eo);
    }
    regfree(&regex);
    return fflush(stdout) == EOF ? 2 : 0;
}
