#!/usr/bin/env bash
# Export the rulesets of this repository to <ruleset name>.json.
set -euo pipefail
cd "$(dirname "$0")/.."

gh api 'repos/{owner}/{repo}/rulesets' --jq '.[] | "\(.id) \(.name)"' |
  while read -r id name; do
    gh api "repos/{owner}/{repo}/rulesets/$id" |
      jq '{id, name, target, source_type, source, enforcement, conditions, rules, bypass_actors}' >"$name.json"
    echo "Exported $name.json"
  done
