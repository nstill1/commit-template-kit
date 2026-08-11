#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'usage: %s <config.yml> <message-file>\n' "$0" >&2
}

if [[ $# -ne 2 ]]; then
  usage
  exit 2
fi

config=$1
message_file=$2

if [[ ! -f "$config" ]]; then
  printf 'config not found: %s\n' "$config" >&2
  exit 2
fi

if [[ ! -f "$message_file" ]]; then
  printf 'message file not found: %s\n' "$message_file" >&2
  exit 2
fi

subject=""
while IFS= read -r line; do
  case "$line" in
    ''|'#'*) continue ;;
    *) subject=$line; break ;;
  esac
done < "$message_file"

if [[ -z "$subject" ]]; then
  printf 'missing commit subject\n' >&2
  exit 1
fi

if (( ${#subject} > 72 )); then
  printf 'subject is longer than 72 characters\n' >&2
  exit 1
fi

if [[ "$subject" != *": "* ]]; then
  printf 'subject must look like type(scope): summary\n' >&2
  exit 1
fi

prefix=${subject%%: *}
summary=${subject#*: }

if [[ "$prefix" != *"("*")"* ]]; then
  printf 'subject needs a scope in parentheses\n' >&2
  exit 1
fi

kind=${prefix%%"("*}
scope=${prefix#*"("}
scope=${scope%")"}

if [[ "$prefix" != "$kind($scope)" ]]; then
  printf 'scope must be a single token\n' >&2
  exit 1
fi

case "$kind" in
  feat|fix|docs|test|refactor|chore|build|ci|perf) ;;
  *) printf 'unknown type: %s\n' "$kind" >&2; exit 1 ;;
esac

if (( ${#summary} < 3 )); then
  printf 'summary is shorter than 3 characters\n' >&2
  exit 1
fi

scopes=$(awk '
  /^allowed:[[:space:]]*$/ { in_allowed = 1; next }
  in_allowed && /^[[:space:]]*-[[:space:]]*/ {
    sub(/^[[:space:]]*-[[:space:]]*/, "", $0)
    sub(/[[:space:]]+$/, "", $0)
    print $0
  }
  in_allowed && !/^[[:space:]]*-/ && NF { in_allowed = 0 }
' "$config")

if [[ -z "$scopes" ]]; then
  printf 'no scopes found in %s\n' "$config" >&2
  exit 2
fi

found=0
while IFS= read -r allowed; do
  if [[ "$scope" == "$allowed" ]]; then
    found=1
    break
  fi
done <<< "$scopes"

if (( found == 0 )); then
  printf 'unknown scope: %s\n' "$scope" >&2
  exit 1
fi

printf 'ok: %s\n' "$subject"
