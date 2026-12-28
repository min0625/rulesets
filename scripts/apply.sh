#!/usr/bin/env bash
# Apply the templates to a repository, overwriting rulesets with the same name.
# Usage: scripts/apply.sh owner/repo [file.json ...]
set -euo pipefail
cd "$(dirname "$0")/.."

repo="${1:?Usage: scripts/apply.sh owner/repo [file.json ...]}"
shift
[ $# -gt 0 ] || set -- *.json

existing="$(gh api "repos/$repo/rulesets?includes_parents=false")"
for file in "$@"; do
  name="$(jq -r .name "$file")"
  id="$(jq -r --arg name "$name" '.[] | select(.name == $name) | .id' <<<"$existing")"
  if [ -n "$id" ]; then
    endpoint=(-X PUT "repos/$repo/rulesets/$id")
  else
    endpoint=(-X POST "repos/$repo/rulesets")
  fi
  jq 'del(.id, .source, .source_type)' "$file" | gh api "${endpoint[@]}" --input - --silent
  echo "Applied $name"
done
