#!/usr/bin/env bash
set -uo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VALIDATOR="$ROOT/validate-commit.sh"
CONFIG="$ROOT/config/scopes.yml"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

failures=0

check_ok() {
  local name=$1
  local message=$2
  printf '%s\n' "$message" > "$TMP/msg"
  if "$VALIDATOR" "$CONFIG" "$TMP/msg" > "$TMP/out" 2>&1; then
    printf 'ok - %s\n' "$name"
  else
    printf 'not ok - %s\n' "$name"
    cat "$TMP/out"
    failures=$((failures + 1))
  fi
}

check_fail() {
  local name=$1
  local message=$2
  printf '%s\n' "$message" > "$TMP/msg"
  if "$VALIDATOR" "$CONFIG" "$TMP/msg" > "$TMP/out" 2>&1; then
    printf 'not ok - %s (accepted)\n' "$name"
    failures=$((failures + 1))
  else
    printf 'ok - %s\n' "$name"
  fi
}

check_ok "valid message" "feat(cli): add template flag"
check_ok "fix scope" "fix(config): read allowed list"
check_fail "missing scope" "feat: add template flag"
check_fail "unknown scope" "feat(web): add page"
check_fail "long subject" "feat(cli): add a very long summary that keeps going past the seventy two character limit"
check_fail "empty message" ""
check_fail "comment only" "# note"

if (( failures > 0 )); then
  printf '%d test(s) failed\n' "$failures" >&2
  exit 1
fi

printf 'all tests passed\n'
