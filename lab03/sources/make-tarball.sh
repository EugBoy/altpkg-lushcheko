#!/bin/bash
set -eu
src=$(cd -- "$(dirname -- "$0")" && pwd)
out=$(realpath -m -- "${1:?output archive}")
d=$(mktemp -d)
trap 'rm -rf -- "$d"' EXIT
mkdir "$d/rdsu-lines-1.0"
cp "$src"/*.[ch] "$src"/{Makefile,compare.sh} "$d/rdsu-lines-1.0/"
tar -C "$d" -czf "$out" rdsu-lines-1.0
