#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
temporary=$(mktemp -d)
trap 'rm -f -- "$temporary"/{input,full,files,openat,path,success}; rmdir -- "$temporary"' EXIT
printf 'alpha\n' >"$temporary/input"
trace() {
    local name=$1 status=0
    shift
    strace -o "$temporary/$name" "$@" cat "$temporary/input" "$temporary/missing" >/dev/null 2>&1 || status=$?
    test "$status" -eq 1
}
trace full
trace files -e trace=%file
trace openat -e trace=openat
trace path -e trace=openat -P "$temporary/input" -P "$temporary/missing"
trace success -e trace=openat -P "$temporary/input" -P "$temporary/missing" -z
previous=2147483647
for name in full files openat path success; do
    count=$(grep -c '^[a-z_0-9]*(' "$temporary/$name")
    printf '%s: %d calls\n' "$name" "$count"
    test "$count" -lt "$previous"
    previous=$count
done
echo 'Path filter, successes and failures:'
grep '^openat(' "$temporary/path"
echo 'Same filter with -z:'
grep '^openat(' "$temporary/success"
