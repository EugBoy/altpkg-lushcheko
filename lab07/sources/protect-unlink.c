#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <string.h>
#include <unistd.h>

int unlink(const char *path)
{
    const char *base = strrchr(path, '/');
    base = base ? base + 1 : path;
    if (strstr(base, "keep-example") != NULL) {
        errno = EPERM;
        return -1;
    }
    int (*next_unlink)(const char *) = dlsym(RTLD_NEXT, "unlink");
    if (next_unlink == NULL) {
        errno = ENOSYS;
        return -1;
    }
    return next_unlink(path);
}
