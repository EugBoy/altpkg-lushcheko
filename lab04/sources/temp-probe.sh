#!/bin/bash
set -eu
file=$(mktemp)
trap 'rm -f -- "$file"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
printf 'temporary data\n' > "$file"
printf '%s\n' "$file"
stat -c '%a' "$file"
case ${1-} in
    error) exit 4 ;;
    wait) while :; do sleep 0.1; done ;;
esac
