#!/bin/bash
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
temp=$(mktemp -d) || exit 1
trap 'rm -rf -- "$temp"' EXIT
passed=0 failed=0 skipped=0
check() {
    local name=$1
    shift
    if ("$@") >"$temp/check.log" 2>&1; then
        printf 'PASS %s\n' "$name"
        passed=$((passed + 1))
    else
        printf 'FAIL %s\n' "$name"
        cat "$temp/check.log"
        failed=$((failed + 1))
    fi
}
prepare() {
    mkdir -p "$temp"/{keys,hash,on,off,missing,hash-build} &&
        cp sources/{configure.ac,Makefile.am,keys.c,no-terminal.sh} "$temp/keys/" &&
        cp sources/hash/{configure.ac,Makefile.am,hashes.c,hashes-test.sh} "$temp/hash/" &&
        (cd "$temp/keys" && autoreconf -fi) &&
        (cd "$temp/hash" && autoreconf -fi)
}
required() {
    cd "$temp/missing" || return 1
    if ac_cv_lib_ncursesw_initscr=no "$temp/keys/configure" >configure.log 2>&1; then
        return 1
    fi
    grep -q 'ncursesw development files are required' configure.log
}
build() {
    (cd "$temp/on" && "$temp/keys/configure" --enable-keypad --with-margin=3 && make check) &&
        (cd "$temp/off" && "$temp/keys/configure" --disable-keypad --with-margin=5 && make check)
}
headers() {
    grep -qx '#define ENABLE_KEYPAD 1' "$temp/on/config.h" &&
        grep -qx '#define KEY_MARGIN 3' "$temp/on/config.h" &&
        grep -qx '/\* #undef ENABLE_KEYPAD \*/' "$temp/off/config.h" &&
        grep -qx '#define KEY_MARGIN 5' "$temp/off/config.h"
}
terminal() {
    for mode in on off; do
        { sleep .2; printf '\033OP'; sleep .3; printf q; } |
            TERM=xterm script -qec "$temp/$mode/rdsu-keys" /dev/null >"$temp/$mode/pty.log" || :
    done
    grep -aq 'KEY_F(1)' "$temp/on/pty.log" &&
        grep -aq 'Press a key' "$temp/off/pty.log" &&
        ! grep -aq 'KEY_F(1)' "$temp/off/pty.log"
}
hash() {
    cd "$temp/hash-build" || return 1
    "$temp/hash/configure" --disable-readline && make check &&
        ldd ./rdsu-hashes >ldd.log && grep -q 'librhash' ldd.log &&
        ! grep -q 'libreadline' ldd.log
}
check autoreconf prepare
check mandatory-library required
check configure-and-tests build
check config-header headers
check pseudo-terminal terminal
check hash hash
if [[ $# -eq 2 ]]; then
    rpm_contents() {
        for package; do
            rpm -qpl "$package" >"$temp/rpm.log" &&
                grep -qx /usr/bin/rdsu-keys "$temp/rpm.log" || return 1
        done
    }
    check rpm rpm_contents "$@"
else
    echo 'SKIP rpm (pass both package paths)'
    skipped=1
fi
printf 'PASS=%d FAIL=%d SKIP=%d\n' "$passed" "$failed" "$skipped"
(( failed == 0 ))
