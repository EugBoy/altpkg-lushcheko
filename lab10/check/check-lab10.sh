#!/bin/bash
set -u
cd "$(dirname "$0")/.."
pass=0 fail=0 skip=0
run() { label=$1; shift; if "$@"; then echo "PASS $label"; ((pass+=1)); else echo "FAIL $label"; ((fail+=1)); fi; }
run syntax bash -n check/check-lab10.sh
run four-formats bash -c 'for f in normal ed context unified; do test -s patchlab/$f.diff || exit 1; done'
run two-hunks bash -c '[[ $(grep -c "^@@" patchlab/both.patch) == 2 ]]'
run forward cmp patchlab/exact.txt patchlab/two.txt
run combined cmp patchlab/merged3.txt patchlab/three.txt
run reverse-patch grep -q PASS_REVERSE logs/patch-basic.txt
run manual-repair cmp patchlab/broken.txt patchlab/broken-expected.txt
run rediff grep -q PASS_REDIFF logs/rediff.txt
run untouched-file cmp patchlab/multi/b.txt patchlab/base.txt
run git-am grep -q 'Update file and documentation' logs/git-am.txt
run upstream-license grep -q 'Permission is hereby granted' project/LICENSE.upstream
if [[ -f packages/fzy.rpm ]]; then run rpm rpm -qp packages/fzy.rpm; else echo 'SKIP rpm'; ((skip+=1)); fi
echo "PASS=$pass FAIL=$fail SKIP=$skip"
(( fail == 0 ))
