#!/bin/bash
set -u
cd "$(dirname "$0")/.."
pass=0 fail=0 skip=0
run() { label=$1; shift; if "$@" ; then echo "PASS $label"; ((pass+=1)); else echo "FAIL $label"; ((fail+=1)); fi; }
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$scratch/locale/ru/LC_MESSAGES"
printf '#define PACKAGE "rdsu-messages"\n' > "$scratch/config.h"
msgfmt po/ru.po -o "$scratch/locale/ru/LC_MESSAGES/rdsu-messages.mo"
cc -I"$scratch" "-DLOCALEDIR=\"$scratch/locale\"" src/messages.c -o "$scratch/messages" || exit 1
check_output() {
    local lang=$1 n=$2 word=$3
    LC_ALL=$lang "$scratch/messages" "$n" > "$scratch/actual"
    if [[ $lang == ru* ]]; then
        printf 'Добро пожаловать в лабораторию\nПеревод обновлён\n%s\n' "$word" > "$scratch/expected"
    else
        printf 'Welcome to our laboratory\nTranslation updated\n%s\n' "$word" > "$scratch/expected"
    fi
    cmp "$scratch/expected" "$scratch/actual"
}
run russian-one check_output ru_RU.UTF-8 1 'Обработан 1 файл'
run russian-two check_output ru_RU.UTF-8 2 'Обработано 2 файла'
run russian-five check_output ru_RU.UTF-8 5 'Обработано 5 файлов'
run russian-eleven check_output ru_RU.UTF-8 11 'Обработано 11 файлов'
run russian-twenty-one check_output ru_RU.UTF-8 21 'Обработан 21 файл'
run russian-twenty-two check_output ru_RU.UTF-8 22 'Обработано 22 файла'
run english-one check_output C 1 'Processed 1 file'
run untranslated-locale check_output de_DE.UTF-8 21 'Processed 21 files'
run shell-syntax bash -n check/check-lab09.sh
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
