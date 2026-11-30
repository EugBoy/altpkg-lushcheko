#!/bin/bash
set -euo pipefail
export LC_ALL=C
binary=$(realpath "$1")
references=$(realpath "$2")
temporary=$(mktemp -d)
trap 'rm -f -- "$temporary"/{scratch,trace,actual}; rmdir -- "$temporary"' EXIT
cd "$temporary"
ulimit -c 0
check() {
    local name=$1 expected=$2 code=0
    shift 2
    strace -o trace "$@" "$binary" >actual || code=$?
    if [[ $name == signal ]]; then
        grep -o 'killed by SIGUSR1' trace >>actual
    fi
    test "$code" -eq "$expected"
    diff -u "$references/$name.expected" actual
    printf 'PASS signal-io %s\n' "$name"
}
check ordinary 0
check read-error 1 -e inject=read:error=EIO:when=2
check retval 1 -e inject=read:retval=0:signal=SIGUSR1:when=2
check signal 138 -e inject=rt_sigaction:error=EINVAL:when=1
