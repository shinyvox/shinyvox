---
group: Start here
summary: "Set up a machine, then start, work on and finish a branch."
---
# Getting started

How to set up the dev environment and work on a branch. For how it is laid out and why, see [dev-environment.md](dev-environment.md).

The examples use the branch `worktree_branch`, which changes the hub and infra.

## Set up a machine (once)

```sh
git clone git@github.com:shinyvox/shinyvox.git ~/Repos/shinyvox/shinyvox
~/Repos/shinyvox/shinyvox/scripts/setup-org.sh
```

## Start a branch

1. Check that each main checkout is on `main`, with nothing uncommitted:

   ```sh
   git -C ~/Repos/shinyvox/shinyvox status
   git -C ~/Repos/shinyvox/infra status
   ```

2. Create a worktree in each repo the work changes, and the branch's workspace:

   ```sh
   ~/Repos/shinyvox/shinyvox/scripts/worktree.sh add worktree_branch shinyvox infra
   ```

   It uses the branch if it exists (locally or on `origin`), or creates it from `main`. It writes `worktree_branch.code-workspace` in the org folder: the branch's worktrees, then the main checkouts of the other repos, labelled `(main)`.

## Work on it

1. Open the branch's workspace.

   - On the host: `code ~/Repos/shinyvox/worktree_branch.code-workspace`.
   - In the devcontainer: run **Dev Containers: Open Workspace in Container…** and pick `~/Repos/shinyvox/worktree_branch.code-workspace`. It uses the org folder's `.devcontainer/` (made by `setup-org.sh`). After the first time, reopen it from **File → Open Recent**. Inside the container, the org folder is `/workspaces`.
2. Start Claude Code in the worktree: `cd ~/Repos/shinyvox/shinyvox-worktree_branch && claude` (in the devcontainer: `/workspaces/shinyvox-worktree_branch`). Do not use `--worktree`. To move a session that is already running, tell it to enter the worktree. Claude Code may ask you to approve the path. The first session in each repo asks you to trust it: accept, or the hub's rules (imported by the repo's `CLAUDE.md`) are not loaded. Once per repo covers all its worktrees.
3. Commit and push in each worktree, and open a PR in each repo.

## Finish

When the branch is merged, remove its worktrees and workspace. Git refuses if a worktree has uncommitted changes. The branch is kept.

```sh
~/Repos/shinyvox/shinyvox/scripts/worktree.sh remove worktree_branch
```

`scripts/worktree.sh list` shows every worktree in every repo.
