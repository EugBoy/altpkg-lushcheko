#define _POSIX_C_SOURCE 200809L
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>

static volatile sig_atomic_t notices;
static volatile sig_atomic_t requests;

static void signal_received(int signum)
{
    if (signum == SIGUSR1)
        ++notices;
    else
        ++requests;
}

static int exercise(void)
{
    const char data[] = "abc";
    char buffer[4];
    int fd = open("scratch", O_CREAT | O_TRUNC | O_RDWR, 0600);
    if (fd < 0)
        return 1;
    if (write(fd, data, 3) != 3 || lseek(fd, 0, SEEK_SET) < 0) {
        close(fd);
        return 1;
    }
    ssize_t size = read(fd, buffer, sizeof(buffer));
    printf("read=%zd\n", size);
    int status = close(fd);
    return size == 3 && status == 0 ? 0 : 1;
}

int main(void)
{
    setvbuf(stdout, NULL, _IOLBF, 0);
    struct sigaction handler = { .sa_handler = signal_received };
    sigemptyset(&handler.sa_mask);
    if (sigaction(SIGUSR1, &handler, NULL) < 0)
        puts("SIGUSR1 handler failed");
    if (sigaction(SIGUSR2, &handler, NULL) < 0)
        puts("SIGUSR2 handler failed");
    while (requests < 2) {
        if (exercise() != 0)
            return 1;
        if (raise(SIGUSR1) != 0 || raise(SIGUSR2) != 0)
            return 1;
        printf("notices=%d requests=%d\n", (int)notices, (int)requests);
    }
    puts("finished");
    return 0;
}
