#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
temp=$(mktemp -d) || exit 1
trap 'rm -rf -- "$temp"' EXIT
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
skip() {
    printf 'SKIP %s\n' "$1"
    skipped=$((skipped + 1))
}
sequence() { diff -u <(printf '2\n5\n8\n') <(build/progression 2 8 3); }
elf() { readelf -n build/progression >"$temp/elf" && grep -q 'Build ID' "$temp/elf"; }
debug() { readelf -SW build/progression >"$temp/sections" && grep -q '\.debug_info' "$temp/sections"; }
scenario() {
    local name=$1
    for run in 1 2 3; do
        gdb -nx -batch -x "check/$name.gdb" build/progression >"$temp/gdb" 2>&1 &&
            grep '^CHECK ' "$temp/gdb" >"$temp/selected" &&
            diff -u "check/$name.expected" "$temp/selected" || return 1
    done
}
check build make -s all
check progression sequence
check build-id elf
check debug-info debug
check gdb-condition scenario condition
check gdb-range scenario range
skip 'system debuginfo and server: separate network and package setup'
if [[ -n ${LAB05_HASHER_WORKDIR:-} ]]; then
    check hasher-packages hsh-run --workdir="$LAB05_HASHER_WORKDIR" --builder -- rpm -q gdb gdbserver
else
    skip 'hasher: LAB05_HASHER_WORKDIR is unset'
fi
skip 'remote and attach: separate target configuration'
printf 'PASS=%d FAIL=%d SKIP=%d\n' "$passed" "$failed" "$skipped"
(( failed == 0 ))
