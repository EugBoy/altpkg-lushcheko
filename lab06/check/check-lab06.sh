#!/bin/bash
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
export LC_ALL=C
passed=0 failed=0 skipped=0
check() {
    local name=$1
    shift
    if ("$@"); then
        printf 'PASS %s\n' "$name"
        passed=$((passed + 1))
    else
        printf 'FAIL %s\n' "$name"
        failed=$((failed + 1))
    fi
}
check build make -s -C sources all
check globs diff -u check/globs.expected <(bash check/globs.sh)
check patterns diff -u check/patterns.expected <(bash check/patterns.sh)
match() {
for re in a+ '^a' '(red|blue)' '[^a-z]' '^[0-9]+$'; do
    diff -u <(grep -E "$re" check/corpus.txt) <(sources/rdsu-regmatch "$re" < check/corpus.txt) || return 1
done
}
check match match
check captures diff -u <(printf 'abc-42\n1: 0:3 abc\n2: 4:6 42\n') <(sources/rdsu-regmatch -c '([a-z]+)-([[:digit:]]+)' <<<abc-42)
compare() {
    diff -u <(sed -E "s/$1/$2/" <<<"$3") <(sources/rdsu-regreplace "$1" "$2" "$3")
}
replacement() {
    compare abc X 'abc abc' || return 1
    compare zz X abc || return 1
    compare '^' START abc || return 1
    compare '$' END abc || return 1
    compare 'a+' '&!' aaa || return 1
    compare '(a)(b)' '\2\1' abc || return 1
    compare '(a)?b' '[\1]' b || return 1
    compare '(a)' '\10' abc || return 1
    compare 'a' '\\' abc || return 1
    compare 'a' '\&' abc || return 1
}
check replacement replacement
diagnose() {
diagnostics=$(mktemp) || return 1
trap 'rm -f -- "$diagnostics"' EXIT
if sources/rdsu-regmatch 2>"$diagnostics"; then exit 1; fi
test -s "$diagnostics" || return 1
if sources/rdsu-regmatch '(' 2>"$diagnostics"; then exit 1; fi
test -s "$diagnostics" || return 1
if sources/rdsu-regreplace '(a)' '\2' a 2>"$diagnostics"; then exit 1; fi
grep -q 'Invalid backreference' "$diagnostics" || return 1
if sources/rdsu-regreplace '(' x a 2>"$diagnostics"; then exit 1; fi
test -s "$diagnostics" || return 1
}
check diagnostics diagnose
if [[ -n ${LAB06_RPM:-} ]]; then
    rpm_contents() {
        diff -u <(printf '/usr/bin/rdsu-regmatch\n/usr/bin/rdsu-regreplace\n') <(rpm -qpl "$LAB06_RPM" | grep '^/usr/bin/' | sort)
    }
    check rpm rpm_contents
else
    printf 'SKIP rpm (LAB06_RPM is unset)\n'
    skipped=$((skipped + 1))
fi
printf 'PASS=%d FAIL=%d SKIP=%d\n' "$passed" "$failed" "$skipped"
(( failed == 0 ))
