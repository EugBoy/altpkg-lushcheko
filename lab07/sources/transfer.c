#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <unistd.h>

enum {
    BAD_ARGUMENTS = 2, SOURCE_OPEN, DESTINATION, SOURCE_READ,
    DESTINATION_WRITE, CLOSE_ERROR, REMOVE_SOURCE
};

static int diagnostic(const char *operation, int status)
{
    perror(operation);
    return status;
}

static int copy_data(int input, int output)
{
    char buffer[16384];
    for (;;) {
        ssize_t bytes = read(input, buffer, sizeof(buffer));
        if (bytes == 0)
            return 0;
        if (bytes < 0) {
            if (errno == EINTR)
                continue;
            return diagnostic("read source", SOURCE_READ);
        }
        for (ssize_t offset = 0; offset < bytes;) {
            ssize_t written = write(output, buffer + offset, (size_t)(bytes - offset));
            if (written < 0 && errno == EINTR)
                continue;
            if (written <= 0) {
                if (written == 0)
                    errno = EIO;
                return diagnostic("write destination", DESTINATION_WRITE);
            }
            offset += written;
        }
    }
}

int main(int argc, char **argv)
{
    if (argc != 3) {
        fprintf(stderr, "Usage: %s SOURCE DESTINATION\n", argv[0]);
        return BAD_ARGUMENTS;
    }
    int source = open(argv[1], O_RDONLY);
    if (source < 0)
        return diagnostic("open source", SOURCE_OPEN);

    int result = 0;
    int destination = -1;
    char *temporary = NULL;
    struct stat source_stat, destination_stat;
    if (fstat(source, &source_stat) < 0) {
        result = diagnostic("stat source", SOURCE_OPEN);
        goto finish;
    }
    if (stat(argv[2], &destination_stat) == 0) {
        if (source_stat.st_dev == destination_stat.st_dev &&
            source_stat.st_ino == destination_stat.st_ino) {
            errno = EINVAL;
            result = diagnostic("source and destination", DESTINATION);
            goto finish;
        }
    } else if (errno != ENOENT) {
        result = diagnostic("stat destination", DESTINATION);
        goto finish;
    }

    if (asprintf(&temporary, "%s.rdsu-XXXXXX", argv[2]) < 0) {
        temporary = NULL;
        result = diagnostic("allocate destination path", DESTINATION);
        goto finish;
    }
    destination = mkstemp(temporary);
    if (destination < 0) {
        result = diagnostic("create destination", DESTINATION);
        free(temporary);
        temporary = NULL;
        goto finish;
    }
    result = copy_data(source, destination);

finish:
    if (close(source) < 0) {
        diagnostic("close source", CLOSE_ERROR);
        if (result == 0)
            result = CLOSE_ERROR;
    }
    if (destination >= 0 && close(destination) < 0) {
        diagnostic("close destination", CLOSE_ERROR);
        if (result == 0)
            result = CLOSE_ERROR;
    }
    if (result == 0 && rename(temporary, argv[2]) < 0)
        result = diagnostic("publish destination", DESTINATION);
    if (result != 0 && temporary != NULL && unlink(temporary) < 0)
        diagnostic("remove temporary destination", DESTINATION);
    free(temporary);
    if (result == 0 && unlink(argv[1]) < 0)
        result = diagnostic("remove source", REMOVE_SOURCE);
    return result;
}
