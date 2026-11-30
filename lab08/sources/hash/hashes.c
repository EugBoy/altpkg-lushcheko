#define _POSIX_C_SOURCE 200809L
#include "config.h"
#include <ctype.h>
#include <errno.h>
#include <rhash.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <unistd.h>
#ifdef HAVE_READLINE
#include <readline/readline.h>
#endif

static unsigned algorithm_id(const char *name)
{
    if (!strcasecmp(name, "md5"))
        return RHASH_MD5;
    if (!strcasecmp(name, "sha1"))
        return RHASH_SHA1;
    if (!strcasecmp(name, "sha256"))
        return RHASH_SHA256;
    return 0;
}

static void hash_command(char *line)
{
    char *name = line + strspn(line, " \t");
    if (!*name)
        return;
    char *argument = name + strcspn(name, " \t");
    if (*argument)
        *argument++ = '\0';
    argument += strspn(argument, " \t");
    unsigned id = algorithm_id(name);
    if (!id || !*argument) {
        fprintf(stderr, "Invalid command: %s\n", name);
        return;
    }
    rhash context = rhash_init(id);
    if (context == NULL) {
        fputs("Cannot initialize hash context\n", stderr);
        return;
    }
    int status;
    if (*argument == '"') {
        size_t length = strlen(++argument);
        if (!length || argument[length - 1] != '"') {
            fputs("Unterminated quoted input\n", stderr);
            rhash_free(context);
            return;
        }
        status = rhash_update(context, argument, length - 1);
    } else {
        FILE *file = fopen(argument, "rb");
        if (!file) {
            perror(argument);
            rhash_free(context);
            return;
        }
        status = rhash_file_update(context, file);
        if (fclose(file) == EOF)
            status = -1;
    }
    if (status < 0 || rhash_final(context, NULL) < 0) {
        fprintf(stderr, "Hashing failed: %s\n", argument);
    } else {
        char digest[129];
        int format = isupper((unsigned char)*name) ? RHPR_BASE64 : RHPR_HEX;
        rhash_print(digest, context, id, format);
        puts(digest);
    }
    rhash_free(context);
}

int main(void)
{
    rhash_library_init();
#ifdef HAVE_READLINE
    if (isatty(STDIN_FILENO)) {
        char *line;
        while ((line = readline("hash> ")) != NULL) {
            hash_command(line);
            free(line);
        }
        return 0;
    }
#endif
    char *line = NULL;
    size_t capacity = 0;
    while (getline(&line, &capacity, stdin) >= 0) {
        line[strcspn(line, "\r\n")] = '\0';
        hash_command(line);
    }
    free(line);
    return ferror(stdin) ? 1 : 0;
}
