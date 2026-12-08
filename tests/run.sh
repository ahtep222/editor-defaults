#!/usr/bin/env bash
# Test harness: syntax checks, rendering, and section assertions.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

fail=0

check() {
  local label=$1
  shift
  if "$@"; then
    printf 'ok   %s\n' "$label"
  else
    printf 'fail %s\n' "$label"
    fail=1
  fi
}

for script in scripts/render.sh scripts/validate.sh tests/run.sh; do
  check "syntax $script" bash -n "$script"
done

check "validate config" bash scripts/validate.sh

rendered=$(bash scripts/render.sh editorconfig.toml)

for pattern in '*' '*.py' '*.go' '*.rs' 'Makefile' '*.md' '*.log'; do
  if printf '%s\n' "$rendered" | grep -Fq "[$pattern]"; then
    printf 'ok   section %s\n' "$pattern"
  else
    printf 'fail section %s\n' "$pattern"
    fail=1
  fi
done

if printf '%s\n' "$rendered" | grep -Fq 'insert_final_newline = false'; then
  printf 'ok   log newline override\n'
else
  printf 'fail log newline override\n'
  fail=1
fi

second=$(bash scripts/render.sh editorconfig.toml)
if [ "$rendered" = "$second" ]; then
  printf 'ok   render is deterministic\n'
else
  printf 'fail render is deterministic\n'
  fail=1
fi

exit "$fail"
