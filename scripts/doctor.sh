#!/usr/bin/env bash
# Check that this machine is set up for ShinyVox (see docs/getting-started.md).
#
#   scripts/doctor.sh          check everything
#   scripts/doctor.sh tools    check only the tools that setup-org.sh needs
#
# Prints one line per check: ok, warn or FAIL. Exits 1 if a check fails. Changes nothing.
set -uo pipefail

HUB="$(cd "$(dirname "$0")/.." && pwd)"
ORG="$(dirname "$HUB")"
HUBNAME="$(basename "$HUB")"

fails=0
ok()   { echo "  ok    $*"; }
warn() { echo "  warn  $*"; }
fail() { echo "  FAIL  $*"; fails=$((fails + 1)); }

# --- Tools that setup-org.sh and worktree.sh need.
if command -v git >/dev/null; then
  version="$(git --version | awk '{print $3}')"   # "2.51.1", also from "2.39.5 (Apple Git-154)"
  major="${version%%.*}"; rest="${version#*.}"; minor="${rest%%.*}"
  if [ "$major" -gt 2 ] || { [ "$major" -eq 2 ] && [ "$minor" -ge 48 ]; }; then
    ok "git $version"
  else
    fail "git $version is too old. Worktrees need git 2.48 or later. Update git."
  fi
else
  fail "git is not installed."
fi

# setup-org.sh uses Python to read and write JSON (the devcontainer and Claude Code settings).
if command -v python3 >/dev/null; then
  ok "python3"
else
  fail "python3 is not installed. setup-org.sh needs it to read and write JSON."
fi

if [ "${1:-}" != tools ]; then
  # --- GitHub access, with the hub's own remote.
  # Never ask for a username or password: without a login, fail.
  if GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=true \
      git -C "$HUB" ls-remote --exit-code origin HEAD >/dev/null 2>&1; then
    ok "GitHub access ($(git -C "$HUB" remote get-url origin))"
  else
    fail "Cannot reach the hub on GitHub. Check your login: gh auth status. The remote must use HTTPS, not SSH: git remote -v"
  fi

  # --- The org folder, as setup-org.sh leaves it.
  for name in "$HUBNAME" $(grep -v '^#' "$HUB/scripts/repos.txt" | awk 'NF {print $1}'); do
    repo="$ORG/$name"
    if [ ! -e "$repo/.git" ]; then
      fail "$name is not cloned at $repo. Run scripts/setup-org.sh."
    elif ! git -C "$repo" rev-parse --verify -q main >/dev/null; then
      fail "$name has no main branch. A worktree cannot be created from it."
    elif [ "$(git -C "$repo" config worktree.useRelativePaths)" != true ]; then
      fail "$name does not use relative worktree paths. Run scripts/setup-org.sh."
    else
      ok "$name"
    fi
  done
  for file in shinyvox.code-workspace .devcontainer/devcontainer.json; do
    if [ -e "$ORG/$file" ]; then
      ok "$file"
    else
      fail "$ORG/$file is missing. Run scripts/setup-org.sh."
    fi
  done

  # --- Where the work runs.
  if [ -f /.dockerenv ] || [ -n "${REMOTE_CONTAINERS:-}" ]; then
    ok "in the devcontainer"
    if command -v claude >/dev/null; then
      ok "claude"
    else
      fail "Claude Code is not installed. Rebuild the devcontainer."
    fi
  elif docker info >/dev/null 2>&1; then
    ok "docker (on the host)"
  else
    warn "Docker is not running. The devcontainer needs it."
  fi
fi

if [ "$fails" -gt 0 ]; then
  echo "$fails check(s) failed. Fix them, then run this script again."
  exit 1
fi
echo "All checks passed."
