#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")"

if [[ ! -r .env.example ]]; then
    printf 'Cannot read .devcontainer/.env.example.\n' >&2
    exit 1
fi

read_answer() {
    printf '%s' "$1" >&2
    if ! IFS= read -r "${@:2}" answer; then
        printf '\nInput ended before setup was complete. No changes written.\n' >&2
        exit 1
    fi
}

confirm() {
    while true; do
        read_answer "$1 [y/N]: "
        case "$answer" in
            [Yy]|[Yy][Ee][Ss]) return 0 ;;
            ''|[Nn]|[Nn][Oo]) return 1 ;;
            *) printf 'Please answer yes or no.\n' >&2 ;;
        esac
    done
}

customise=false
if confirm 'Would you like to customise .devcontainer/.env?'; then
    customise=true
fi

if [[ -L .env || ( -e .env && ! -f .env ) ]]; then
    printf 'Refusing to replace .devcontainer/.env: not a regular file.\n' >&2
    exit 1
fi

if [[ -f .env ]] && ! confirm 'Replace the existing .devcontainer/.env?'; then
    printf 'Existing .devcontainer/.env left unchanged.\n'
    exit 0
fi

output=$(mktemp .env.XXXXXX)
trap 'rm -f -- "$output"' EXIT

if [[ $customise == false ]]; then
    cat .env.example > "$output"
else
    while IFS= read -r -u 4 line || [[ -n $line ]]; do
        if [[ ! $line =~ ^([A-Z_][A-Z_0-9]*)=(.*)$ ]]; then
            printf '%s\n' "$line" >&3
            continue
        fi

        key=${BASH_REMATCH[1]}
        default=${BASH_REMATCH[2]}
        default=${default#\"}
        default=${default%\"}
        if [[ $key == *_PASSWORD ]]; then
            read_answer "$key [Enter for default]: " -s
            [[ ! -t 0 ]] || printf '\n' >&2
        else
            read_answer "$key [$default]: "
        fi

        if [[ -z $answer ]]; then
            printf '%s\n' "$line" >&3
        else
            answer=${answer//\\/\\\\}
            answer=${answer//\"/\\\"}
            answer=${answer//\$/\\\$}
            printf '%s="%s"\n' "$key" "$answer" >&3
        fi
    done 3>"$output" 4<.env.example
fi

mv -f -- "$output" .env
printf 'Created .devcontainer/.env. You can now open the Dev Container.\n'
