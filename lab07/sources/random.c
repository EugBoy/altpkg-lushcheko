#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(int argc, char **argv)
{
    if (argc != 2)
        return 2;
    srand((unsigned int)getpid());
    for (int i = 0; i < 5; ++i)
        printf("%s %d\n", argv[1], rand());
    return 0;
}
