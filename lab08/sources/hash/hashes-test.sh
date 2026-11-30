#!/bin/sh
set -eu
d=$(mktemp -d)
trap 'rm -f "$d/data" "$d/errors" "$d/actual" "$d/expected"; rmdir "$d"' EXIT
printf abc >"$d/data"
{
    md5sum "$d/data" | cut -d ' ' -f1
    sha1sum "$d/data" | cut -d ' ' -f1
    sha256sum "$d/data" | cut -d ' ' -f1
    openssl dgst -sha256 -binary "$d/data" | base64
} >"$d/expected"
printf 'md5 "abc"\nunknown "abc"\nsha1 %s\nsha256 "abc"\nSha256 %s\n' "$d/data" "$d/data" |
    ./rdsu-hashes >"$d/actual" 2>"$d/errors"
grep -q '^Invalid command: unknown$' "$d/errors"
diff -u "$d/expected" "$d/actual"
