#!/usr/bin/env bash
# Runs once when the devcontainer is created.
set -euo pipefail
CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-/home/vscode/.claude}"

pip install --upgrade pip

# Claude Code's config lives in a named volume (see compose.yaml) so the login and
# sessions survive rebuilds. Docker creates the volume owned by root: take it over.
sudo chown vscode:vscode "$CLAUDE_CONFIG_DIR"

# Container-only permissions. Copied once, so changes made in the container are kept.
if [ ! -f "$CLAUDE_CONFIG_DIR/settings.json" ]; then
  cp .devcontainer/claude-settings.json "$CLAUDE_CONFIG_DIR/settings.json"
fi

# The repos are mounted from the host, so their owner differs from this user. Trust them.
git config --global --add safe.directory '*'
