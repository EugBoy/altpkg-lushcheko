#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
temporary=$(mktemp -d)
trap 'rm -f -- "$temporary"/{read.c,read,baseline,single,range,input,single.out,range.out}; rmdir -- "$temporary"' EXIT
cat >"$temporary/read.c" <<'SOURCE'
#include <fcntl.h>
#include <stdio.h>
#include <unistd.h>

int main(int argc, char **argv)
{
    if (argc != 2)
        return 2;
    int fd = open(argv[1], O_RDONLY);
    if (fd < 0)
        return 1;
    for (int i = 0; i < 3; ++i) {
        char byte;
        printf("read %d: %zd\n", i + 1, read(fd, &byte, 1));
    }
    return close(fd) == 0 ? 0 : 1;
}
SOURCE
cc -Wall -Wextra "$temporary/read.c" -o "$temporary/read"
printf abc >"$temporary/input"
strace -y -e trace=read -o "$temporary/baseline" "$temporary/read" "$temporary/input" >/dev/null
first=$(awk '/^read\(/{++n;if ($0 ~ /\/input>/) {print n;exit}}' "$temporary/baseline")
strace -e trace=read -e "inject=read:error=EIO:when=$first" -o "$temporary/single" "$temporary/read" "$temporary/input" >"$temporary/single.out"
strace -e trace=read -e "inject=read:error=EIO:when=$first+" -o "$temporary/range" "$temporary/read" "$temporary/input" >"$temporary/range.out"
test "$(grep -c INJECTED "$temporary/single")" -eq 1
test "$(grep -c INJECTED "$temporary/range")" -eq 3
echo "strace -e inject=read:error=EIO:when=$first"
cat "$temporary/single.out"
echo "strace -e inject=read:error=EIO:when=$first+"
cat "$temporary/range.out"
