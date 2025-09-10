#!/usr/bin/env bash
set -euo pipefail

ORG="ingka-group-digital"         # <-- replace with your organization name
TEAM_SLUG="byt"       # <-- replace with your team slug
mkdir -p $PROJECTS

echo "⚙️ Cloning repos for team '$TEAM_SLUG'..."

gh api --paginate /orgs/$ORG/teams/$TEAM_SLUG/repos --jq '.[] | select(.archived == false) | .ssh_url' \
  | while read -r repo; do
    repo_name=$(basename "$repo" .git)
    echo "➡️  Cloning $repo_name"
    git clone "$repo" "$PROJECTS/$repo_name"
  done

echo "✅ All repos cloned into $PROJECTS"
