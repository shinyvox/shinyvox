#!/usr/bin/env bash
# Set up the ShinyVox org folder: the folder that holds the hub and every other repo.
#   ~/Repos/shinyvox/            org folder (not a repo)
#     shinyvox/                  the hub (this repo)
#     infra/                     component repos, beside the hub
#     shinyvox.code-workspace    copied from org/ once, then yours
# Safe to run again: it only adds what's missing and never overwrites your copies.
set -euo pipefail

HUB="$(cd "$(dirname "$0")/.." && pwd)"
ORG="$(dirname "$HUB")"

# 1. Clone component repos that are missing. Keep in step with docs/repos.md.
while read -r name url; do
  if [ ! -d "$ORG/$name" ]; then
    echo "Cloning $name into $ORG/$name"
    git clone "$url" "$ORG/$name"
  fi
done <<'EOF'
infra git@github.com:shinyvox/infra.git
EOF

# 2. Relative worktree paths, so worktrees still work when the org folder is mounted
#    somewhere else (devcontainer, sandbox). Needs git 2.48 or later everywhere.
for repo in "$ORG"/*/; do
  if [ -d "$repo/.git" ]; then
    git -C "$repo" config worktree.useRelativePaths true
  fi
done

# 3. The VS Code workspace: copy the template once. After that the copy is yours.
for template in "$HUB"/org/*; do
  target="$ORG/$(basename "$template")"
  if [ ! -e "$target" ]; then
    cp "$template" "$target"
    echo "Copied $(basename "$template") to $ORG"
  elif ! cmp -s "$template" "$target"; then
    echo "$(basename "$template") differs from the template in org/. Compare: diff '$template' '$target'"
  fi
done
