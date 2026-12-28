#!/usr/bin/env bash
# Export a repository's rulesets to <ruleset name>.json in the root of this repository.
#
# Usage: scripts/export.sh [owner/repo]   (default: the repository of this clone)
set -euo pipefail

cd "$(dirname "$0")/.."

repo="${1:-$(git remote get-url origin | sed -E 's#(\.git)?/?$##; s#.*[:/]([^/]+/[^/]+)$#\1#')}"

ids="$(gh api --paginate "repos/$repo/rulesets?includes_parents=false&per_page=100" --jq '.[].id')"
if [ -z "$ids" ]; then
  echo "No rulesets found in $repo" >&2
  exit 1
fi

exported=" "
for id in $ids; do
  # Keep the same fields, in the same order, as "Export ruleset" in the GitHub UI.
  # GitHub omits bypass_actors when the token cannot edit the ruleset, so fail rather than drop it.
  json="$(gh api "repos/$repo/rulesets/$id" | jq '
    if has("bypass_actors") then . else error("bypass_actors is missing: admin access is required") end
    | {id, name, target, source_type, source, enforcement, conditions, rules, bypass_actors}')"

  name="$(jq -r .name <<<"$json")"
  case "$name" in
    */*) echo "Ruleset name cannot be used as a file name: $name" >&2; exit 1 ;;
  esac

  printf '%s' "$json" >"$name.json" # no trailing newline, as in the UI export
  exported="$exported$id "
  echo "Exported $name.json"
done

# A ruleset that was renamed or deleted leaves its old file behind.
for file in *.json; do
  case "$exported" in
    *" $(jq -r .id "$file") "*) [ "$file" = "$(jq -r .name "$file").json" ] && continue ;;
  esac
  echo "Warning: $file does not match any ruleset in $repo; delete it if it is no longer needed" >&2
done
