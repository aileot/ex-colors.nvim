#!/usr/bin/env bash
# Print the next semver after base tag $1, from Conventional Commit subjects on stdin.
# Mirrors release-please's default strategy: breaking -> major, feat -> minor, else patch.
set -Ceu -o pipefail

base="${1:-v0.0.0}"
base="${base#v}"
IFS=. read -r major minor patch <<<"$base"

re_major='^[a-z]+(\([^)]*\))?!:'
re_minor='^feat(\([^)]*\))?:'

bump="patch"
while IFS= read -r subject || [ -n "$subject" ]; do
  type=$(printf '%s' "$subject" | tr '[:upper:]' '[:lower:]')
  if [[ "$type" =~ $re_major ]]; then
    bump=major
    break
  elif [[ "$type" =~ $re_minor ]]; then
    bump=minor
  fi
done

case "$bump" in
major) echo "$((major + 1)).0.0" ;;
minor) echo "$major.$((minor + 1)).0" ;;
*) echo "$major.$minor.$((patch + 1))" ;;
esac
