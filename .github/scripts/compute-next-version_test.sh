#!/usr/bin/env bash
set -Ceu -o pipefail

root=$(git rev-parse --show-toplevel)
script="$root/.github/scripts/compute-next-version.sh"

check() {
  local expected="$1" base="$2" input="$3" actual
  actual=$(printf '%s\n' "$input" | "$script" "$base")
  if [ "$actual" != "$expected" ]; then
    echo "FAIL: base=$base input=$(printf '%s' "$input" | tr '\n' ';') expected=$expected actual=$actual" >&2
    exit 1
  fi
}

check 1.8.1 v1.8.0 'chore(default-colors): auto update on nvim v0.14.0-nightly+8a7d6a8'
check 1.8.1 v1.8.0 'fix: repair thing'
check 1.9.0 v1.8.0 'feat: add thing'
check 1.9.0 v1.8.0 'feat(presets): add thing
fix: unrelated'
check 2.0.0 v1.8.0 'feat!: breaking thing'
check 2.0.0 v1.8.0 'refactor(core)!: breaking thing'
check 1.8.1 v1.8.0 'fix: alert!: not breaking'
check 0.1.0 v0.0.0 'feat: first feature'

actual=$(printf '%s' 'feat: no trailing newline' | "$script" v1.8.0)
if [ "$actual" != "1.9.0" ]; then
  echo "FAIL: no trailing newline expected=1.9.0 actual=$actual" >&2
  exit 1
fi

echo "compute-next-version: all checks passed"
