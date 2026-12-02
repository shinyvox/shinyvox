---
group: How we work
summary: "The shared devcontainer and Claude Code setup."
---
# Devcontainer environment

How the shared devcontainer and Claude Code setup work, for every ShinyVox repo.

- Compose-based devcontainer (`.devcontainer/compose.yaml`). Dependencies are sibling services. No docker-in-docker, no host Docker socket.
- Apps run in the workspace container and listen on `0.0.0.0`. Simulators, emulators and Chrome run on the host.
- The devcontainer holds no infrastructure credentials. Privileged work runs in CI, or on the host as break-glass.

## Claude setup

`CLAUDE_CONFIG_DIR=.claude-config` relocates Claude Code's user scope into this repo, so it applies to every ShinyVox repo opened in the container. Committed: `settings.json`, `CLAUDE.md`, `skills/` (not `skills/synced/`), `agents/`, `projects/*/memory/`. Everything else there (credentials, sessions, caches) is gitignored. Install plugins at user scope. Component-specific config goes in that repo's `.claude/`.
