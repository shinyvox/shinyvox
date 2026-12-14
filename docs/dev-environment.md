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
- VS Code workspaces live in the org folder, one per view. `shinyvox.code-workspace` opens the main checkouts. Each branch in progress has its own, `{branch}.code-workspace`, which opens that branch's worktrees, and always the hub, because the hub holds the context: the hub's worktree if the branch changes the hub, or else its main checkout. A branch's workspace is created with its worktrees and deleted with them. Workspace files are not in any repo.

## Worktrees

- Make a worktree only in the repos the work changes, beside the main checkouts, named `{repo}-{branch}` (e.g. `infra-fix-typo`). Use the same branch name in each.
- A branch can be checked out in one folder only.
- Worktrees use relative paths. Every git that opens these repos must be 2.48 or later.
- A new branch starts from your local `main`. `scripts/worktree.sh` never changes `main`: if a main checkout is behind `origin/main`, not on `main`, or has uncommitted changes, it warns and asks before it continues.
- Create worktrees with `scripts/worktree.sh`, not Claude Code (`claude --worktree`, the desktop app). Claude Code puts them inside the repo, under `.claude/worktrees/`, where editors show every file twice.
- To work with an agent session, open the session's folder.

## The devcontainer

- Compose-based (`.devcontainer/compose.yaml`). Dependencies such as databases are sibling services. No docker-in-docker and no host Docker socket.
- It mounts the org folder at `/workspaces`. The hub is at `/workspaces/shinyvox`, with the other repos and worktrees beside it.
- The base image is Ubuntu 24.04. Relative worktrees need git 2.48 or later, which Debian doesn't ship; on Ubuntu the git feature installs a prebuilt release from the git-core PPA instead of building it from source.
- Apps run in the container and listen on `0.0.0.0`. Simulators, emulators and Chrome run on the host.

### GitHub access

The devcontainer uses a GitHub token, not your SSH key. The token is optional: without it, the devcontainer starts, but git and `gh` have no token for GitHub.

- **The token** is a fine-grained token made by your own GitHub account, because you direct the work in the devcontainer. What it does on GitHub shows as you. Its resource owner is `shinyvox`. It covers all repositories, with read and write access to Contents, Pull requests and Issues. Give it an expiry.
- **On the host,** keep the token in a secret store, such as the macOS Keychain. Do not write it to a file. Start VS Code with the token in the environment variable `SHINYVOX_GH_TOKEN`. If VS Code is already running, quit it first, or it does not get the variable.
- **In the devcontainer,** `devcontainer.json` passes the variable in as `GH_TOKEN`. `gh` reads it, and `post-create.sh` makes git use it.
- **Remotes stay on SSH.** The host and the devcontainer share the repos, so do not change the remotes. In the devcontainer only, git rewrites `git@github.com:` to HTTPS, because the token does not work over SSH.
- **Your own credentials can also get in.** VS Code shares the host's git credentials and SSH agent with the devcontainer. The token does not limit those.

To check the token, run `gh auth status` in the devcontainer.

## Claude Code

- **Shared settings** are in each repo's `.claude/settings.json` (committed). They apply wherever Claude Code runs, the host included: the `.env` deny, and in component repos, read access to the hub.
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
