#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
TEMPLATE="$ROOT/.gitmessage"
UNSET=0

usage() {
  cat <<'EOF'
usage: install.sh [--template PATH] [--unset]

Set or clear the local git commit.template value.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --template|-t)
      if [[ $# -lt 2 ]]; then
        printf 'missing value for %s\n' "$1" >&2
        exit 2
      fi
      TEMPLATE=$2
      shift 2
      ;;
    --unset)
      UNSET=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if (( UNSET == 1 )); then
  git config --local --unset commit.template || true
  printf 'cleared local commit.template\n'
  exit 0
fi

if [[ ! -f "$TEMPLATE" ]]; then
  printf 'template not found: %s\n' "$TEMPLATE" >&2
  exit 2
fi

git config --local commit.template "$TEMPLATE"
printf 'commit.template=%s\n' "$TEMPLATE"
