#!/bin/bash
set -u
cd "$(dirname "$0")/.."
pass=0 fail=0 skip=0
run() { label=$1; shift; if "$@" ; then echo "PASS $label"; ((pass+=1)); else echo "FAIL $label"; ((fail+=1)); fi; }
run shell-syntax bash -n "$0"
run translation-valid msgfmt --check -o /dev/null po/ru.po
run no-fuzzy bash -c '! grep -E "^#,.*fuzzy" po/ru.po'
run three-plurals grep -q 'msgstr\[2\]' po/ru.po
run domain grep -q 'bindtextdomain(PACKAGE,LOCALEDIR)' src/messages.c
run autotools grep -q 'AM_GNU_GETTEXT' configure.ac
run optional-feature grep -q 'ENABLE_EXTRA' src/messages.c
run package-languages grep -q '/locale/\*/LC_MESSAGES/' specs/rdsu-messages.spec
if [[ -d packages ]]; then
 run rpm-off rpm -qp packages/off.rpm
 run rpm-on rpm -qp packages/on.rpm
else echo 'SKIP rpm (packages not provided)'; ((skip+=1)); fi
echo "PASS=$pass FAIL=$fail SKIP=$skip"
(( fail == 0 ))
