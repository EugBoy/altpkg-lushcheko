#!/bin/bash
set -euo pipefail
export LD_LIBRARY_PATH="$PWD"
mkdir -p test-output
for binary in lines-direct lines-archive lines-shared; do
    for argc in 0 1 3; do
        case $argc in
            0) args=() ;;
            1) args=(alpha) ;;
            3) args=(alpha beta gamma) ;;
        esac
        result=0
        "./$binary" "${args[@]}" > "test-output/$binary-$argc.out" 2> "test-output/$binary-$argc.err" || result=$?
        if (( argc == 0 )); then test "$result" -eq 1; else test "$result" -eq 0; fi
    done
done
for argc in 0 1 3; do
    for stream in out err; do
        cmp "test-output/lines-direct-$argc.$stream" "test-output/lines-archive-$argc.$stream"
        cmp "test-output/lines-direct-$argc.$stream" "test-output/lines-shared-$argc.$stream"
        cmp "test-output/lines-archive-$argc.$stream" "test-output/lines-shared-$argc.$stream"
    done
done
printf 'All output comparisons passed.\n'
