#!/bin/bash
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
export LC_ALL=C
directory=$(mktemp -d) || exit 1
trap 'rm -f -- "$directory"/{trace,source,destination,stderr}; rmdir -- "$directory"' EXIT
passed=0 failed=0 skipped=0
check() {
    local name=$1
    shift
    if "$@"; then
        printf 'PASS %s\n' "$name"
        passed=$((passed + 1))
    else
        printf 'FAIL %s\n' "$name"
        failed=$((failed + 1))
    fi
}
trace() {
    strace -fo "$directory/trace" -e execve sh -c '/bin/cat check/input.txt; /bin/true' >/dev/null &&
        test "$(grep -c 'execve(' "$directory/trace")" -eq 3
}
preload() {
    diff -u check/random.expected <(LD_PRELOAD="$PWD/sources/fixed-random.so" sources/random label)
}
injection() {
    cp check/input.txt "$directory/source" || return 1
    local code=0
    strace -o "$directory/trace" -e inject=read:error=EIO:when=2 sources/rdsu-transfer "$directory/source" "$directory/destination" 2>"$directory/stderr" || code=$?
    test "$code" -eq 5 && cmp check/input.txt "$directory/source" &&
        test ! -e "$directory/destination" && grep -q 'INJECTED' "$directory/trace"
}
check build make -s -C sources all
check trace trace
check cumulative-filters bash check/trace-filters.sh
check preload preload
check transfer-and-signals make -s -C sources check
check injection injection
check injection-range bash check/inject-range.sh
if [[ -n ${LAB07_RPM:-} ]]; then
    rpm_contents() {
        rpm -qpl "$LAB07_RPM" >"$directory/trace" &&
            grep -qx /usr/bin/rdsu-transfer "$directory/trace" &&
            grep -qx /usr/bin/rdsu-signal-io "$directory/trace"
    }
    check rpm rpm_contents
else
    echo 'SKIP rpm (LAB07_RPM is unset)'
    skipped=1
fi
printf 'PASS=%d FAIL=%d SKIP=%d\n' "$passed" "$failed" "$skipped"
(( failed == 0 ))
