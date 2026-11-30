#!/bin/bash
set -eu
cd "$(dirname "$0")"
export LC_ALL=C
for expression in 'a' 'a.c' '[0-9]' '[^a-z]' '(red|blue)' 'a*' 'a+' '^a' 'a$' '^[a-zA-Z_][a-zA-Z_0-9]*$' '^[0-9]+$'; do
    printf '%s: ' "$expression"
    grep -Ec "$expression" corpus.txt
done
printf 'zaaaab\n' | grep -Eob 'a|aa|aaaa'
diff -u <(grep '^a\{2,4\}$' corpus.txt) <(grep -E '^a{2,4}$' corpus.txt)
grep '^\([a-z]\+\) \1$' corpus.txt
printf 'abc abc abc\n' | sed 's/abc/X/'
printf 'abc abc abc\n' | sed 's/abc/X/g'
printf 'abc abc abc\n' | sed 'y/abc/XYZ/'
printf 'abc-42\n' | sed -E 's/(([a-z]+)-([[:digit:]]+))/\3:\2 (\1)/'
