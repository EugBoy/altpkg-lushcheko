#!/bin/bash
set -euo pipefail
binary=$(realpath "$1")
temp=$(mktemp -d)
trap 'chmod -R u+rwX -- "$temp"; rm -rf -- "$temp"' EXIT
cd "$temp"
export LC_ALL=C
run() {
    local label=$1 expected=$2 code=0
    shift 2
    "$binary" "$@" 2>diagnostic || code=$?
    if (( code != expected )); then
        printf 'FAIL %s: expected=%d actual=%d\n' "$label" "$expected" "$code"
        cat diagnostic
        exit 1
    fi
    printf 'PASS %s: exit=%d\n' "$label" "$code"
    cat diagnostic
}
printf 'alpha\nbeta\n' >expected
run arguments 2
run missing 3 missing destination
test ! -e destination
cp expected source
chmod 000 source
if (( EUID != 0 )); then
    run unreadable 3 source destination
    test -e source && test ! -e destination
fi
chmod 600 source
mkdir blocked
chmod 500 blocked
if (( EUID != 0 )); then
    run unwritable 4 source blocked/destination
    test -e source && test ! -e blocked/destination
fi
run same-file 4 source source
cmp source expected
printf 'prior destination\n' >destination
run overwrite 0 source destination
cmp destination expected
test ! -e source
mkdir input-directory
run read-directory 5 input-directory incomplete
test -d input-directory && test ! -e incomplete
