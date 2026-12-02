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

- **Shared settings** are in `.claude/settings.json` (committed). They apply wherever Claude Code runs in this repo, the host included: the `.env` deny and the shared plugins. Each repo has its own `.claude/settings.json`.
- **Personal settings** go in `.claude/settings.local.json` (gitignored) or your own `~/.claude`.
- **In the devcontainer,** Claude Code's config (login, sessions, memory) lives in the `claude-config` volume, so it survives rebuilds. On first create, `.devcontainer/claude-settings.json` is copied in. It allows tools without asking, in the container only.
