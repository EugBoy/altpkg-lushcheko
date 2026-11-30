#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
child=
cleanup() {
    if [[ -n $child ]]; then
        kill "$child" 2>/dev/null || :
        wait "$child" 2>/dev/null || :
    fi
    rm -f "$work/target" "$work/ready" "$work/gdb.log"
    rmdir "$work"
}
trap cleanup EXIT
scope=$(cat /proc/sys/kernel/yama/ptrace_scope)
if [[ $scope != 1 ]]; then
    printf 'This experiment expects ptrace_scope=1, got %s\n' "$scope" >&2
    exit 2
fi
cc -Wall -Wextra -g sources/consent-target.c -o "$work/target"
run_case() {
    local mode=$1
    shift
    "$work/target" "$@" >"$work/ready" &
    child=$!
    for _ in {1..30}; do
        grep -q '^ready$' "$work/ready" && break
        sleep .1
    done
    grep -q '^ready$' "$work/ready"
    printf '$ gdb -nx -batch -p %s (%s)\n' "$child" "$mode"
    gdb -nx -batch -ex 'set debuginfod enabled off' -ex "attach $child" \
        -ex 'bt 2' -ex detach >"$work/gdb.log" 2>&1 || :
    if [[ $mode == consent ]]; then
        grep -E '^#1.*main|detached' "$work/gdb.log"
        grep -q '^#1.*main' "$work/gdb.log"
    else
        grep '^ptrace: Operation not permitted' "$work/gdb.log"
    fi
    kill "$child"
    wait "$child" 2>/dev/null || :
    child=
}
printf 'kernel.yama.ptrace_scope=%s\n' "$scope"
run_case baseline
run_case consent --authorize-controller
run_case baseline
test "$(cat /proc/sys/kernel/yama/ptrace_scope)" = "$scope"
