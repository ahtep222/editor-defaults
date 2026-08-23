#!/usr/bin/env bash
# Cross-check editorconfig.toml against the rendered .editorconfig.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

config=editorconfig.toml
target=.editorconfig
status=0

if [ ! -f "$config" ]; then
  printf 'missing %s\n' "$config" >&2
  exit 1
fi

if [ ! -f "$target" ]; then
  printf 'missing %s\n' "$target" >&2
  exit 1
fi

if ! grep -q '^root = true$' "$target"; then
  printf 'root flag missing from %s\n' "$target" >&2
  status=1
fi

patterns=$(grep -E '^pattern = ' "$config" | sed -e 's/^pattern = "//' -e 's/"$//')

while IFS= read -r pattern; do
  if [ -z "$pattern" ]; then
    continue
  fi
  if ! grep -Fq "[$pattern]" "$target"; then
    printf 'section missing for pattern %s\n' "$pattern" >&2
    status=1
  fi
done <<< "$patterns"

languages=$(grep -c '^\[\[language\]\]$' "$config")
sections=$(grep -c '^\[' "$target")

if [ "$((languages + 1))" -ne "$sections" ]; then
  printf 'section count mismatch: %s languages, %s sections\n' "$languages" "$sections" >&2
  status=1
fi

exit "$status"
