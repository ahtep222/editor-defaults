#!/usr/bin/env bash
# Render editorconfig.toml into an .editorconfig document on stdout.
set -euo pipefail

config=${1:-editorconfig.toml}
if [ ! -f "$config" ]; then
  printf 'missing config: %s\n' "$config" >&2
  exit 1
fi

trim() {
  local value=$1
  value=${value%%#*}
  value=${value#"${value%%[![:space:]]*}"}
  value=${value%"${value##*[![:space:]]}"}
  printf '%s' "$value"
}

unquote() {
  local value=$1
  if [ "${#value}" -ge 2 ] && [ "${value:0:1}" = '"' ]; then
    value=${value:1:${#value}-2}
  fi
  printf '%s' "$value"
}

section=""
globals=""
defaults=""
blocks=""
name=""
pattern=""
keys=()

flush_language() {
  if [ -n "$name" ]; then
    local header=${pattern:-*.$name}
    blocks+=$'\n'"[${header}]"$'\n'
    if [ "${#keys[@]}" -gt 0 ]; then
      local item
      for item in "${keys[@]}"; do
        blocks+="$item"$'\n'
      done
    fi
  fi
  name=""
  pattern=""
  keys=()
}

while IFS= read -r raw || [ -n "$raw" ]; do
  line=$(trim "$raw")
  if [ -z "$line" ]; then
    continue
  fi
  case "$line" in
    '[global]')
      section=global
      ;;
    '[defaults]')
      section=defaults
      ;;
    '[[language]]')
      flush_language
      section=language
      ;;
    *=*)
      key=$(trim "${line%%=*}")
      value=$(unquote "$(trim "${line#*=}")")
      case "$section" in
        global)
          globals+="$key = $value"$'\n'
          ;;
        defaults)
          defaults+="$key = $value"$'\n'
          ;;
        language)
          case "$key" in
            name) name=$value ;;
            pattern) pattern=$value ;;
            *) keys+=("$key = $value") ;;
          esac
          ;;
      esac
      ;;
  esac
done < "$config"

flush_language

printf '# Generated from editorconfig.toml by scripts/render.sh\n'
printf '%s' "$globals"
printf '\n[*]\n%s' "$defaults"
printf '%s' "$blocks"
