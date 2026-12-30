#!/usr/bin/env bash
# Sets the rules on GitHub that no file in a repository can: who may merge and release, and what main needs.
# Per repository, as rules for the whole organization need a paid plan. Run it again to update.
# Why: `dec-people-merge` in factory. Actor 5 is the role of administrator: people, never factory's App.
set -euo pipefail

# Creates the ruleset on stdin, or replaces the one of that name.
ruleset() {
    local repository=$1 rules id
    rules=$(cat)
    id=$(gh api "repos/ontofora/$repository/rulesets" | jq --argjson new "$rules" '.[] | select(.name == $new.name) | .id')
    gh api --method "$([ -n "$id" ] && echo PUT || echo POST)" "repos/ontofora/$repository/rulesets${id:+/$id}" \
        --input - --jq '"\(.source), \(.name): \(.enforcement)"' <<< "$rules"
}

# .github tools ontofora - not applied yet, they have no `ci` GitHub workflow
[ $# -gt 0 ] || set -- qms template factory scytale edric
for repository in "$@"; do
    # A pull request, a green `ci`, no force push and no deletion.
    # An administrator may merge a pull request that is red, but not push to main.
    ruleset "$repository" << 'JSON'
{
  "name": "main",
  "target": "branch",
  "enforcement": "active",
  "conditions": {"ref_name": {"include": ["~DEFAULT_BRANCH"], "exclude": []}},
  "bypass_actors": [{"actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "pull_request"}],
  "rules": [
    {"type": "deletion"},
    {"type": "non_fast_forward"},
    {"type": "pull_request", "parameters": {"required_approving_review_count": 0, "dismiss_stale_reviews_on_push": false, "require_code_owner_review": false, "require_last_push_approval": false, "required_review_thread_resolution": false}},
    {"type": "required_status_checks", "parameters": {"strict_required_status_checks_policy": false, "required_status_checks": [{"context": "ci", "integration_id": 15368}]}}
  ]
}
JSON
    # Only administrators can update `main` and `feature/**`
    # A ruleset of its own: who may pass this one still has to keep to `main`.
    ruleset "$repository" << 'JSON'
{
  "name": "people merge",
  "target": "branch",
  "enforcement": "active",
  "conditions": {"ref_name": {"include": ["~DEFAULT_BRANCH", "refs/heads/feature/**"], "exclude": []}},
  "bypass_actors": [{"actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "always"}],
  "rules": [{"type": "update"}]
}
JSON
    # Only administrators can make, move or delete a `v*` tag
    ruleset "$repository" << 'JSON'
{
  "name": "people release",
  "target": "tag",
  "enforcement": "active",
  "conditions": {"ref_name": {"include": ["refs/tags/v*"], "exclude": []}},
  "bypass_actors": [{"actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "always"}],
  "rules": [{"type": "creation"}, {"type": "update"}, {"type": "deletion"}]
}
JSON
done
