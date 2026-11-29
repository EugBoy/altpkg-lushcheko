#!/bin/bash
set -euo pipefail
lab=$(cd -- "$(dirname -- "$0")/.." && pwd)
export XDG_CONFIG_HOME
XDG_CONFIG_HOME=$(mktemp -d)
trap 'rm -rf -- "$XDG_CONFIG_HOME"' EXIT
app=${1:-"$lab/sources/rdsu-tasks-1.0.sh"}
"$app" add 'Prepare the build'
"$app" add 'Read the log'
"$app" add 'Check the package'
"$app" done 2
"$app" list | diff -u "$lab/check/expected.txt" -
test "$(wc -l < "$XDG_CONFIG_HOME/rdsu-tasks/tasks.tsv")" -eq 3
printf 'Three entries retained, status and spaces verified.\n'
