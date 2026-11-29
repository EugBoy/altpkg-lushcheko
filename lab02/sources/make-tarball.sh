#!/bin/bash
set -eu
src=$(cd -- "$(dirname -- "$0")" && pwd)
out=$(realpath -m -- "${1:?output archive}")
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
mkdir "$stage/rdsu-show-1.0"
cp "$src/show.c" "$src/Makefile" "$stage/rdsu-show-1.0/"
tar -C "$stage" -czf "$out" rdsu-show-1.0
