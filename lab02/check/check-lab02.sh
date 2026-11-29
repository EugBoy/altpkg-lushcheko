#!/bin/bash
set -u -o pipefail
export LC_ALL=C
lab=$(cd -- "$(dirname -- "$0")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir "$scratch/sources"
cp "$lab/sources/Makefile" "$lab/sources/show.c" "$scratch/sources/"
cd "$lab" || exit 1
passed=0 failed=0 skipped=0
check() {
    local name=$1
    shift
    if "$@" > "$scratch/result" 2>&1; then
        printf 'PASS %s\n' "$name"
        passed=$((passed + 1))
    else
        printf 'FAIL %s\n' "$name"
        cat "$scratch/result"
        failed=$((failed + 1))
    fi
}
terminal() {
    cmp logs/clear-direct.bin logs/clear-terminfo.bin &&
        test -s logs/terminfo-diff.txt &&
        grep -q '^intr=03 erase=7f kill=15 eof=04' logs/controls.txt &&
        python3 check/test-controls.py &&
        grep -Eq ' 5f 08 [[:xdigit:]]{2}$' logs/man-overstrike.txt
}
program() {
    make -C "$scratch/sources" &&
        python3 check/test-pty.py "$scratch/sources/Show" check/sample.txt "$scratch/correct" &&
        python3 check/test-pty.py "$scratch/sources/Show" check/sample.txt "$scratch/unknown" unknown
}
errors() {
    local app="$scratch/sources/Show"
    ! "$app" > "$scratch/stdout" 2> "$scratch/stderr" &&
        test ! -s "$scratch/stdout" && grep -q 'Usage:' "$scratch/stderr" &&
        ! "$app" check/no-file > "$scratch/stdout" 2> "$scratch/stderr" &&
        test ! -s "$scratch/stdout" && test -s "$scratch/stderr"
}
make_logs() {
    grep -q 'undefined reference' logs/link-error.txt &&
        grep -q 'Nothing to be done' logs/make.txt &&
        grep -q 'executable and object absent' logs/make.txt &&
        grep -q 'missing separator' logs/make-space.txt &&
        grep -q 'No rule to make target' logs/make-missing.txt
}
build_logs() {
    grep -q 'usr/include/ncurses' logs/devel-files.txt &&
        grep -q 'GROUP(/usr/lib64/libncurses.so.6 -ltinfo)' logs/linker-files.txt &&
        grep -q 'sisyphus_check' logs/packager-before.log &&
        grep -q 'Evgen Lushcheko' logs/packager-macro.txt &&
        grep -q 'Packager.*Evgen Lushcheko' logs/packager-rpm.txt &&
        grep -Fxq '/usr/bin/Show' logs/rpm-files.txt &&
        grep -q 'libncurses.so.6' logs/rpm-missing-library.txt &&
        grep -q 'libncurses.so.6' logs/rpm-requires.txt &&
        grep -q 'package libncurses-devel is not installed' logs/runtime-install.txt &&
        grep -q 'pages=3' logs/terminal-runtime/terminal-status.txt
}
repository_logs() {
    grep -q 'SRPMS.hasher/rdsu-show-' logs/repo-files.txt &&
        grep -q 'x86_64/.*rdsu-show-debuginfo-' logs/repo-files.txt &&
        test -s logs/debuginfo-files.txt &&
        test ! -s logs/rpm-intersection.txt
}
check 'Terminal modes, capabilities and bytes' terminal
check 'Program and interactive pagination' program
check 'Missing arguments and file failures' errors
check 'Linker and make diagnostics' make_logs
check 'RPM build and runtime dependencies' build_logs
check 'Repository and debug subpackage' repository_logs
if [[ -n ${HASHER_WORKDIR:-} ]]; then
    check 'Hasher repository present' test -d "$HASHER_WORKDIR/repo/x86_64"
else
    printf 'SKIP Installed hasher repository (set HASHER_WORKDIR)\n'
    skipped=$((skipped + 1))
fi
printf 'PASS=%s FAIL=%s SKIP=%s\n' "$passed" "$failed" "$skipped"
(( failed == 0 ))
