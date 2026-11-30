#!/usr/bin/env bash
set -euo pipefail
if (( $# != 2 )); then
    printf 'Usage: %s GDB_WORKDIR GDBSERVER_WORKDIR\n' "$0" >&2
    exit 2
fi
client=$1
server=$2
if [[ $(realpath "$client") == "$(realpath "$server")" ]]; then
    printf 'Choose two different Hasher environments.\n' >&2
    exit 2
fi
cd "$(dirname "$0")/.."
make -s all
logs=$(mktemp -d)
server_process=
cleanup() {
    if [[ -n $server_process ]]; then
        kill "$server_process" 2>/dev/null || :
        wait "$server_process" 2>/dev/null || :
    fi
    rm -f "$logs/client" "$logs/server"
    rmdir "$logs"
}
trap cleanup EXIT
for location in "$client" "$server"; do
    hsh-copy --workdir="$location" build/progression /usr/src/progression
    hsh-copy --workdir="$location" --rooter /etc/resolv.conf /etc/resolv.conf
done
hsh-run --workdir="$client" --builder -- /bin/mkdir -p /usr/src/sources
hsh-copy --workdir="$client" sources/progression.c /usr/src/sources/progression.c
hsh-run --workdir="$client" --builder -- id
hsh-run --workdir="$server" --builder -- id
printf "%s\n" "Two Hasher directories: $client $server" "Server binds to 127.0.0.1:23459; GDB resolves localhost."
timeout 30s hsh-run --workdir="$server" --builder --mountpoints=/proc -- \
    gdbserver --once 127.0.0.1:23459 /usr/src/progression 2 8 3 >"$logs/server" 2>&1 &
server_process=$!
for _ in {1..35}; do
    grep -q 'Listening on port' "$logs/server" && break
    sleep .2
done
if ! grep -q 'Listening on port' "$logs/server"; then
    cat "$logs/server"
    exit 1
fi
if ! hsh-run --workdir="$client" --builder --mountpoints=/proc -- /bin/sh -c '
    cd /usr/src
    gdb -nx -batch /usr/src/progression \
        -ex "set debuginfod enabled off" \
        -ex "target remote localhost:23459" \
        -ex "break generate" -ex continue -ex "info args" -ex list -ex continue
' >"$logs/client" 2>&1; then
    cat "$logs/client" "$logs/server"
    exit 1
fi
wait "$server_process"
server_process=
grep -E 'Listening on port|Remote debugging from host|Child exited|^[258]$' "$logs/server"
grep -E 'Breakpoint 1,|^first =|^last =|^step =|exited normally' "$logs/client"
grep -q '^first = 2$' "$logs/client"
grep -q '^last = 8$' "$logs/client"
grep -q '^step = 3$' "$logs/client"
grep -q 'exited normally' "$logs/client"
