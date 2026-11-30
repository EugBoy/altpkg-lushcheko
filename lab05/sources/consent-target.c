#include <stdio.h>
#include <sys/prctl.h>
#include <unistd.h>

int main(int argc, char **argv)
{
    (void)argv;
    if (argc > 1 && prctl(PR_SET_PTRACER, (unsigned long)getppid(), 0, 0, 0) < 0) {
        perror("prctl");
        return 1;
    }
    puts("ready");
    fflush(stdout);
    for (;;)
        pause();
}
