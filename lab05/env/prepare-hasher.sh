#!/usr/bin/env bash
set -euo pipefail
workdir=$HOME/rdsu/hasher
mountpoints=
prepare_only=0
role=--builder
packages=(gdb)
while (( $# )); do
    case $1 in
        --workdir|--mountpoints|--package)
            if (( $# < 2 )) || [[ -z $2 || $2 == --* ]]; then
                printf 'Option needs a value: %s\n' "$1" >&2
                exit 2
            fi
            case $1 in
                --workdir) workdir=$2 ;;
                --mountpoints) mountpoints=$2 ;;
                --package) packages+=("$2") ;;
            esac
            shift 2 ;;
        --rooter) role=--rooter; shift ;;
        --prepare-only) prepare_only=1; shift ;;
        --help)
            printf '%s\n' 'Usage: prepare-hasher.sh [--workdir DIR] [--package NAME] [--mountpoints LIST] [--rooter] [--prepare-only]'
            exit 0 ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; exit 2 ;;
    esac
done
if [[ ! -x $workdir/chroot/bin/sh ]]; then
    mkdir -p -- "$workdir"
    hsh --initroot-only --workdir="$workdir"
fi
hsh-copy --workdir="$workdir" --rooter /etc/resolv.conf /etc/resolv.conf
hsh-install --workdir="$workdir" -- "${packages[@]}"
hsh-run --workdir="$workdir" --builder -- rpm -q "${packages[@]}"
if (( ! prepare_only )); then
    options=()
    if [[ -n $mountpoints ]]; then
        options+=("--mountpoints=$mountpoints")
    fi
    exec hsh-shell --workdir="$workdir" "$role" "${options[@]}"
fi
