#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

int main(int argc, char **argv)
{
    if (argc != 2)
        return 2;
    size_t length = strlen(argv[1]);
    int comparison = strcmp(argv[1], "example");
    int file = open(argv[1], O_RDONLY);
    if (file < 0)
        return 1;
    char byte;
    ssize_t amount = read(file, &byte, 1);
    if (close(file) < 0 || amount < 0)
        return 1;
    printf("length=%zu comparison=%d read=%zd\n", length, comparison, amount);
    return 0;
}
