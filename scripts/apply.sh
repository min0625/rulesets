#!/usr/bin/env bash
# Apply ruleset JSON files to a repository.
# A ruleset with the same name and target is overwritten; otherwise a new one is created.
#
# Usage: scripts/apply.sh [--dry-run] owner/repo [file.json ...]   (default: every template)
set -euo pipefail

usage() {
  echo "Usage: $0 [--dry-run] owner/repo [file.json ...]" >&2
  exit 2
}

dry_run=false
if [ "${1:-}" = "--dry-run" ]; then
  dry_run=true
  shift
fi

repo="${1:-}"
case "$repo" in
  -* | */*/*) usage ;;
  ?*/?*) shift ;;
  *) usage ;;
esac

if [ $# -eq 0 ]; then
  set -- "$(dirname "$0")"/../*.json
fi

existing="$(gh api --paginate "repos/$repo/rulesets?includes_parents=false&per_page=100" --jq '.[]')"

for file in "$@"; do
  # id, source and source_type describe where the file was exported from, not the rules.
  body="$(jq '{name, target, enforcement, conditions, rules, bypass_actors}' "$file")"
  name="$(jq -r .name <<<"$body")"
  id="$(jq -r --argjson new "$body" 'select(.name == $new.name and .target == $new.target) | .id' <<<"$existing")"

  if [ -n "$id" ]; then
    action=Update method=PUT path="repos/$repo/rulesets/$id"
  else
    action=Create method=POST path="repos/$repo/rulesets"
  fi

  echo "$action $name in $repo"
  if [ "$dry_run" = false ]; then
    gh api --method "$method" "$path" --input - --silent <<<"$body"
  fi
done
