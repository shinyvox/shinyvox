#!/usr/bin/env bash
# Runs once when the devcontainer is created.
set -euo pipefail
CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-/home/vscode/.claude}"

# Claude Code's config lives in a named volume (see compose.yaml) so the login and
# sessions survive rebuilds. Docker creates the volume owned by root: take it over.
sudo chown vscode:vscode "$CLAUDE_CONFIG_DIR"

# Claude Code: the native build, installed as this user into ~/.local, so it updates itself.
# Not the devcontainer feature: features run as root, so its npm install is root-owned and can't update.
curl -fsSL https://claude.ai/install.sh | bash

# Container-only permissions. Copied once, so changes made in the container are kept.
if [ ! -f "$CLAUDE_CONFIG_DIR/settings.json" ]; then
  cp .devcontainer/claude-settings.json "$CLAUDE_CONFIG_DIR/settings.json"
fi

# The repos are mounted from the host, so their owner differs from this user. Trust them.
git config --global --add safe.directory '*'

# GitHub: git gets GH_TOKEN (see devcontainer.json) from gh. The token only works over HTTPS, so
# rewrite SSH remotes here: the repos are shared with the host, where they stay on SSH.
# --force: set it up even if there is no token yet.
gh auth setup-git --hostname github.com --force
git config --global --replace-all url."https://github.com/".insteadOf "git@github.com:"
