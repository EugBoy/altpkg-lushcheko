#!/bin/bash
set -u -o pipefail
export LC_ALL=C
lab=$(cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cp "$lab"/sources/*.[ch] "$lab"/sources/{Makefile,compare.sh} "$work/"
cd "$lab" || exit 1
passed=0 failed=0 skipped=0
check() {
    local text=$1
    shift
    if "$@" > "$work/result" 2>&1; then
        printf 'PASS %s\n' "$text"
        passed=$((passed+1))
    else
        printf 'FAIL %s\n' "$text"
        cat "$work/result"
        failed=$((failed+1))
    fi
}
stages() {
    grep -Fxq 'exit=1' logs/no-args-status.txt &&
        grep -q 'void emit_line' logs/preprocessor.txt &&
        grep -q 'multiple definition' logs/duplicate-symbol.txt &&
        grep -q cc1 logs/gcc-trace.txt &&
        grep -q collect2 logs/gcc-trace.txt
}
symbols_and_libc() {
    test "$(grep -cE ' [BD] line_number$' logs/symbols.txt)" -eq 1 &&
        grep -q ' U line_number' logs/symbols.txt &&
        grep -q 'libc.so.6' logs/ldd-direct.txt
}
make_graph() {
    test "$(wc -l < logs/make-one-module.txt)" -eq 2 &&
        grep -q 'up to date' logs/make-no-header-edge.txt &&
        test "$(grep -c '\.c$' logs/make-header-edge.txt)" -eq 3 &&
        grep -q 'up to date' logs/make-phony.txt
}
libraries() {
    grep -qx output.o logs/ar.txt &&
        grep -qx counter.o logs/ar.txt &&
        grep -q 'not a dynamic executable' logs/static-after.txt &&
        grep -q recompile logs/no-pic.txt &&
        grep -q 'liblines.so.1 => not found' logs/unresolved-library.txt &&
        grep -q 'liblines.so.1 =>' logs/resolved-library.txt
}
compare() {
    make -C "$work" check &&
        cmp check/expected.txt "$work/test-output/lines-direct-3.out" &&
        grep -q 'differ' logs/modified-one-fail.txt
}
rpm_logs() {
    grep -qx '/usr/bin/rdsu-lines-shared' logs/rpm-files.txt &&
        grep -qx '/usr/bin/rdsu-lines-archive' logs/rpm-files.txt &&
        grep -q 'liblines.so.1' logs/rpm-provides.txt &&
        grep -q 'liblines.so.1 => /' logs/rpm-ldd.txt &&
        grep -q 'rdsu-lines-debuginfo' logs/rpm-artifacts.txt &&
        cmp logs/installed-archive.txt logs/installed-shared.txt
}
check 'Preprocess, compile and link' stages
check 'Defined symbols and libc' symbols_and_libc
check 'Selective recompilation and phony targets' make_graph
check 'Archive, PIC and dynamic loader' libraries
check 'Compare stdout and stderr' compare
check 'RPM installation and loader logs' rpm_logs
if [[ -n ${HASHER_WORKDIR:-} ]]; then
    check 'Installed RPM' hsh-run --workdir="$HASHER_WORKDIR" --builder -- rpm -q rdsu-lines
else
    printf 'SKIP Installed RPM (set HASHER_WORKDIR)\n'
    skipped=$((skipped+1))
fi
printf 'PASS=%s FAIL=%s SKIP=%s\n' "$passed" "$failed" "$skipped"
(( failed == 0 ))
