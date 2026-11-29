#!/bin/bash
set -u -o pipefail
export LC_ALL=C
cd -- "$(dirname -- "$0")/.." || exit 1
passed=0 failed=0
check() {
    local label=$1
    shift
    if "$@"; then
        printf 'PASS %s\n' "$label"
        passed=$((passed+1))
    else
        printf 'FAIL %s\n' "$label"
        failed=$((failed+1))
    fi
}
shell_log() {
    grep -Fxq 'unexported=<>' logs/shell.txt &&
        grep -Fxq 'exported=<parent>' logs/shell.txt &&
        grep -Fxq 'parent=<parent>' logs/shell.txt &&
        grep -Fxq 1 logs/pipeline.txt
}
text_log() {
    test -s logs/join-pid.txt &&
        grep -q 'is not sorted' logs/join-locale.txt &&
        grep -q '52 44 53 55 0a' logs/bytes.txt &&
        grep -Eq '^0[[:space:]]' logs/moreutils.txt
}
package() {
    grep -qx dialog logs/rpm-requires.txt &&
        grep -q dialog logs/install-without-dialog.txt &&
        cmp check/expected.txt logs/installed-output.txt
}
gear() {
    cmp logs/compare-manual.txt logs/compare-gear.txt &&
        grep -qx 'rdsu-tasks 1.0 alt1' logs/gear-versions.txt &&
        grep -qx 'rdsu-tasks 1.1 alt2' logs/gear-versions.txt &&
        grep -qx 'pending=2' logs/count-versions.txt
}
check 'Shell and pipeline' shell_log
check 'Temporary files and signals' python3 check/check-temp.py
check 'Text tools and locale' text_log
check 'Task updates' bash check/check-tasks.sh
check 'Dialog in a pseudo-terminal' grep -aq 'RDSU Task List' logs/dialog.txt
check 'RPM requirements and installation' package
check 'GEAR export and both versions' gear
printf 'PASS=%s FAIL=%s\n' "$passed" "$failed"
(( failed == 0 ))
