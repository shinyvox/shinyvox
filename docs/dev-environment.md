---
group: How we work
summary: "The org folder, worktrees, the devcontainer and Claude Code setup."
---
# Dev environment

Where ShinyVox code lives on your machine, where work runs, and how Claude Code is set up. It applies to every ShinyVox repo. To set up a machine and work on a branch, see [getting-started.md](getting-started.md).

## Overview

The environment has three parts:

1. **The org folder** holds the code: every repo, side by side, and a folder for each branch in progress.
2. **The devcontainer** runs the work. It mounts the org folder, so it sees all ShinyVox code and nothing else on your machine.
3. **Claude Code** works in a branch folder, on the host or in the devcontainer, with shared settings from the repo.

```
~/Repos/shinyvox/                    org folder (not a repo)
    shinyvox/                        hub: main checkout, on main
    infra/                           component: main checkout, on main
    shinyvox-{branch}/               worktree: hub, on your branch
    infra-{branch}/                  worktree: infra, on your branch
    shinyvox.code-workspace          VS Code workspace: the main checkouts
    {branch}.code-workspace          VS Code workspace: the worktrees for your branch
~/Repos/shinyvox-secrets/            secrets repo: outside, never mounted

devcontainer:  ~/Repos/shinyvox/  →  /workspaces/
```

A name in braces, such as `{branch}`, is a placeholder for your own value.

## The org folder

- Each repo is cloned into the org folder, in a folder named after the repo. `docs/repos.md` lists them.
- Main checkouts stay on `main`. Nobody works in them: they are the base for worktrees.
- `scripts/setup-org.sh` (in the hub) sets the org folder up: it clones the repos and prepares the folder for worktrees, VS Code and the devcontainer. It is safe to run again.
- `scripts/doctor.sh` checks that the machine and the org folder are set up. It changes nothing.
- VS Code workspaces live in the org folder, one per view. `shinyvox.code-workspace` opens the main checkouts. Each branch in progress has its own, `{branch}.code-workspace`, which opens that branch's worktrees and no main checkouts. A branch's workspace is created with its worktrees and deleted with them. Workspace files are not in any repo.

## Worktrees

- A branch gets a worktree of every repo, beside the main checkouts, named `{repo}-{branch}` (e.g. `infra-fix-typo`). The branch has the same name in each. You then see the whole set in one window, and never a main checkout beside a worktree.
- Push only the repos you change. When you remove the branch, it is deleted in the repos where it has no commits of its own.
- A branch can be checked out in one folder only.
- Worktrees use relative paths. Every git that opens these repos must be 2.48 or later.
- A new branch starts from your local `main`. `scripts/worktree.sh` never changes `main`: if a main checkout is behind `origin/main`, not on `main`, or has uncommitted changes, it warns and asks before it continues.
- Create worktrees with `wt` in the devcontainer, or `scripts/worktree.sh` on the host. `wt` (`scripts/wt`) uses `worktree.sh`, and also opens the branch's window. Do not create them with Claude Code (`claude --worktree`, the desktop app). Claude Code puts them inside the repo, under `.claude/worktrees/`, where editors show every file twice.
- To work with an agent session, open the session's folder.

## The devcontainer

- Compose-based (`.devcontainer/compose.yaml`). Dependencies such as databases are sibling services. No docker-in-docker and no host Docker socket.
- It mounts the org folder at `/workspaces`. The hub is at `/workspaces/shinyvox`, with the other repos and worktrees beside it.
- The base image is Ubuntu 24.04. Relative worktrees need git 2.48 or later, which Debian doesn't ship; on Ubuntu the git feature installs a prebuilt release from the git-core PPA instead of building it from source.
- Apps run in the container and listen on `0.0.0.0`. Simulators, emulators and Chrome run on the host.

### GitHub access

The devcontainer uses a GitHub token. Without it, the devcontainer starts, but git and `gh` cannot push or open pull requests.

- **The token** is a fine-grained token made by your own GitHub account, because you direct the work in the devcontainer. What it does on GitHub shows as you. [getting-started.md](getting-started.md#1-set-up-a-machine-once) has the permissions, and how to create it and log in.
- **The login** is in the `gh-config` volume, so it survives rebuilds. You log in once, with `gh auth login`. `post-create.sh` makes git use the same login.
- **Remotes use HTTPS,** on the host and in the devcontainer. They share the repos, so they share the remote addresses, and the token does not work over SSH.
- **The host has its own login,** with more access than the token. Keep it out of the devcontainer: set `dev.containers.gitCredentialHelperConfigLocation` to `none` in VS Code. VS Code also forwards the host's SSH agent, so any key loaded there can be used in the devcontainer.

To check the login, run `gh auth status` in the devcontainer.

## Claude Code

- **Shared settings** are in each repo's `.claude/settings.json` (committed). They apply wherever Claude Code runs, the host included: the `.env` deny, and in component repos, read access to the hub.
- **Shared MCP servers** are in each repo's `.mcp.json` (committed), and `.claude/settings.json` approves them by name (`enabledMcpjsonServers`). There is one:
  - `aws-knowledge`: AWS's hosted [Knowledge MCP server](https://awslabs.github.io/mcp/servers/aws-knowledge-mcp-server). It gives AWS docs, API references, What's New posts and which services and features each region has. It needs no AWS account and no credentials, so it fits the rule of no infrastructure credentials in the devcontainer. AWS limits how often it can be called.
- **Personal settings** go in `.claude/settings.local.json` (gitignored) or your own `~/.claude`.
- **In the devcontainer,** Claude Code is the native build, installed by `post-create.sh` as `vscode`, so it can update itself. The devcontainer feature for Claude Code installs it with npm as root, so updates fail. For the same reason the node feature doesn't install pnpm (`pnpmVersion: none`): no repo uses it, and the feature's copy is root-owned. If a repo needs pnpm, install it as `vscode`.
- **In the devcontainer,** Claude Code's config (login, sessions, memory) is in the `claude-config` volume, so it survives rebuilds. On first create, `.devcontainer/claude-settings.json` is copied in. It allows tools without asking, in the container only.

## Why it is set up this way

- **No submodules.** The hub lists the repos in `docs/repos.md` instead (the "home repo" pattern). Submodules cost us:

  - a hub commit for every component change;
  - empty or separately cloned components in each worktree;
  - Claude Code worktree bugs.

  **Devcontainers and Docker Sandboxes.** Both mount one host folder. Mounting the whole org folder keeps git working in every repo and worktree. (aspirational) Not yet tested in a Docker Sandbox.
- **Agents see only the org folder.** The secrets repo stays outside it.
- **Relative worktree paths,** so worktrees work wherever the org folder is mounted.
- **No infrastructure credentials in the devcontainer.** Privileged work runs in CI, or on the host as break-glass.
