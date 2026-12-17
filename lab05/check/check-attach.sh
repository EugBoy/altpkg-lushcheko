#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
scope=$(cat /proc/sys/kernel/yama/ptrace_scope)
printf 'kernel.yama.ptrace_scope=%s\n' "$scope"
sleep 60 &
child=$!
trap 'kill "$child" 2>/dev/null' EXIT
gdb -nx -batch -p "$child" -ex 'bt 1' -ex detach >/tmp/attach-check.log 2>&1
case "$scope" in
    0) grep -q 'detached' /tmp/attach-check.log ;;
    *) grep -qi 'not permitted' /tmp/attach-check.log || grep -qi 'не позволена' /tmp/attach-check.log ;;
esac
