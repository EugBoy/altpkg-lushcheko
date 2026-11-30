#!/bin/sh
diagnostic=$(./rdsu-keys </dev/null 2>&1)
status=$?
test "$status" -eq 2 && test "$diagnostic" = 'standard input is not a terminal'
