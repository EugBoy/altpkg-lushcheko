#!/bin/bash
set -eu
export LC_ALL=C
work=$(mktemp -d)
trap 'rmdir "$work" 2>/dev/null || rm -f -- "$work"/{a1.txt,a2.txt,ab.txt,b1.log,x9.txt,note.md}; rmdir "$work" 2>/dev/null || :' EXIT
cd "$work"
touch a1.txt a2.txt ab.txt b1.log x9.txt note.md
echo suffix: *.txt
echo question: a?.txt
echo set: a[12].txt
echo range: a[1-2].txt
echo excluded: a[!12].txt
case a2.txt in a[1-2].txt) echo case: match;; esac
echo unmatched: z*.txt
set -f
echo noglob: *.txt
