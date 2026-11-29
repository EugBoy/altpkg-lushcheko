#!/bin/bash
set -u -o pipefail
cd -- "$(dirname -- "$0")/.." || exit 1
passed=0
failed=0
test_case() {
    local title=$1
    shift
    if "$@"; then
        printf 'PASS %s\n' "$title"
        passed=$((passed + 1))
    else
        printf 'FAIL %s\n' "$title"
        failed=$((failed + 1))
    fi
}
host() {
    grep -q 'p11/branch/x86_64' env/repos.txt &&
        test -s env/host-packages.txt &&
        grep -qx enabled logs/host-check.txt &&
        grep -qx active logs/host-check.txt
}
library() {
    grep -q '/png.h' logs/libpng-analysis.txt &&
        grep -q 'libpng16.so -> libpng16.so.16' logs/libpng-analysis.txt &&
        grep -q '^libpng-devel-' logs/libpng-analysis.txt
}
hasher() {
    grep -q 'Created RPM build directory tree' logs/hasher-init.log &&
        grep -q 'builder)' logs/hasher-roles.txt &&
        grep -q 'root)' logs/hasher-roles.txt
}
empty() {
    grep -q 'Wrote: .*lushcheko-empty.*src.rpm' logs/build-lushcheko-empty.log &&
        grep -q 'Wrote: .*lushcheko-empty.*noarch.rpm' logs/build-lushcheko-empty.log &&
        grep -qx 'lushcheko-empty-1.0-alt1.noarch' logs/empty-check.txt
}
script() {
    cmp check/expected.txt logs/script-actual.txt &&
        grep -Fxq '/usr/bin/lushcheko-lab01' logs/script-check.txt &&
        grep -Fxq '/bin/sh' logs/script-check.txt &&
        grep -q 'lushcheko-lab01: command not found' logs/script-check.txt
}
rebuild() {
    cmp logs/{manual,auto}-package.txt &&
        test -s logs/host-only.txt &&
        test "$(wc -l < logs/chroot-packages.txt)" -lt "$(wc -l < env/host-packages.txt)"
}
test_case 'Host tools and repositories' host
test_case 'PNG runtime and development packages' library
test_case 'Hasher roles and build tree' hasher
test_case 'Empty package and source RPM' empty
test_case 'Script package, installation and removal' script
test_case 'Rebuild and package comparison' rebuild
printf 'PASS=%s FAIL=%s\n' "$passed" "$failed"
(( failed == 0 ))
