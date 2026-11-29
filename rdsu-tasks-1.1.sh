#!/bin/bash
set -eu
config=${XDG_CONFIG_HOME:-"$HOME/.config"}/rdsu-tasks
mkdir -p -- "$config"
data=$config/tasks.tsv
touch -- "$data"
response=
trap 'if [[ -n $response ]]; then rm -f -- "$response"; fi' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

add() {
    local description=$1
    if [[ -z $description || $description == *$'\n'* || $description == *$'\t'* ]]; then
        printf 'Expected a nonempty line without tabs.\n' >&2
        return 2
    fi
    printf '0\t%s\n' "$description" >> "$data"
}

complete() {
    local number=$1
    if [[ ! $number =~ ^[1-9][0-9]*$ ]] || [[ -z $(sed -n "${number}p" "$data") ]]; then
        printf 'Task does not exist.\n' >&2
        return 2
    fi
    sed -i "${number}s/^0/1/" "$data"
}

list() {
    awk -F '\t' 'BEGIN { print "Pending:" }
        $1 == 0 { print NR ". " $2 }
        $1 == 1 { done[++n] = NR ". " $2 }
        END { print "Completed:"; for (i = 1; i <= n; i++) print done[i] }' "$data"
}

interactive() {
    local action number state title
    local -a menu
    response=$(mktemp)
    while dialog --title 'RDSU Task List' --menu 'Choose an operation' 15 63 5 \
        add 'Add task' list 'List tasks' done 'Mark done' quit 'Exit' 2>"$response"; do
        action=$(<"$response")
        case $action in
            add)
                if dialog --inputbox 'Task description' 8 60 2>"$response"; then
                    add "$(<"$response")"
                fi ;;
            list) dialog --msgbox "$(list)" 16 66 ;;
            done)
                menu=()
                number=0
                while IFS=$'\t' read -r state title; do
                    number=$((number+1))
                    if [[ $state == 0 ]]; then menu+=("$number" "$title"); fi
                done < "$data"
                if (( ${#menu[@]} == 0 )); then
                    dialog --msgbox 'No pending tasks.' 8 48
                elif dialog --menu 'Choose a task' 16 66 8 "${menu[@]}" 2>"$response"; then
                    complete "$(<"$response")"
                fi ;;
            quit) return 0 ;;
        esac
    done
}

case ${1-} in
    '') interactive ;;
    add) [[ $# == 2 ]] && add "$2" ;;
    done) [[ $# == 2 ]] && complete "$2" ;;
    list) [[ $# == 1 ]] && list ;;
    count) [[ $# == 1 ]] && awk -F '\t' '$1 == 0 { n++ } END { print n + 0 }' "$data" ;;
    *) printf 'Usage: rdsu-tasks [add TEXT|done NUMBER|list|count]\n' >&2; exit 2 ;;
esac
