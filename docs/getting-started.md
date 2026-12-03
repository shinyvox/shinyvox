---
group: Start here
summary: "Step by step: set up a machine, then start, work on and finish a branch."
---
# Getting started

This guide takes you from nothing to a pull request, one step at a time. Do part 1 once. Do parts 2 to 4 for each branch.

For how the environment is laid out and why, see [dev-environment.md](dev-environment.md).

## Read this first

Three terms:

- **[Org folder](domain-language.md)**: the folder that holds every ShinyVox repo, side by side. This guide puts it at `~/Repos/shinyvox`. In the devcontainer, the same folder is `/workspaces`.
- **Main checkout**: the folder you get when you clone a repo, such as `~/Repos/shinyvox/infra`. It stays on `main`. You do not work in it.
- **Worktree**: a second folder for the same repo, on your branch. You work in a worktree.

Two rules for the commands:

- A name in braces is a placeholder. Replace it, braces included, with your own value: `{branch}` is your branch name, and `{repo}` is a repo folder such as `shinyvox` or `infra`.
- Each step says where to do it: on the host, or in the devcontainer. The org folder is `~/Repos/shinyvox` on the host and `/workspaces` in the devcontainer.

## Before you start

Install these on the host:

- Docker, or an app that runs Docker containers. Start it.
- [VS Code](https://code.visualstudio.com/), with the [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) extension.
- git 2.48 or later. To check, run `git --version`.
- Python 3. To check, run `python3 --version`.

You also need:

- An SSH key on your GitHub account. To check, run `ssh -T git@github.com`.
- An account to log in to Claude Code.

## 1. Set up a machine (once)

1. On the host, clone the hub into the org folder:

   ```sh
   git clone git@github.com:shinyvox/shinyvox.git ~/Repos/shinyvox/shinyvox
   ```

2. On the host, run the setup script:

   ```sh
   ~/Repos/shinyvox/shinyvox/scripts/setup-org.sh
   ```

   It clones the other repos and prepares the org folder for VS Code and the devcontainer. It then checks the result. Every line of the check must start with `ok`. If a line starts with `FAIL`, do what the line says, then run the script again. It is safe to run again.

3. On the host, open the org folder in the devcontainer:

   1. Open VS Code.
   2. Open the command palette (**View → Command Palette…**).
   3. Run **Dev Containers: Open Workspace in Container…**.
   4. Pick `~/Repos/shinyvox/shinyvox.code-workspace`.

   The first time, VS Code builds the devcontainer. Wait until it finishes.

4. In the devcontainer, log in to Claude Code:

   1. In the VS Code window that opened, open a terminal (**Terminal → New Terminal**). If VS Code asks for a folder, pick the hub.
   2. Run `claude`.
   3. Follow the steps to log in. The login stays when the devcontainer is rebuilt.
   4. Claude Code asks if you trust the folder. Accept. If you do not, the hub's rules are not loaded.
   5. Type `/exit`.

5. In the devcontainer, check the setup. In the same terminal, run:

   ```sh
   /workspaces/shinyvox/scripts/doctor.sh
   ```

The machine is ready when:

- `doctor.sh` prints `All checks passed.` in the devcontainer, and
- `claude` starts without asking you to log in.

## 2. Start a branch

On the host, create a worktree in each repo the work changes. You do this on the host because the next step, to open the branch's workspace in the devcontainer, also starts there.

```sh
~/Repos/shinyvox/shinyvox/scripts/worktree.sh add {branch} {repo}...
```

For example, for a branch `fix-typo` that changes the hub and infra:

```sh
~/Repos/shinyvox/shinyvox/scripts/worktree.sh add fix-typo shinyvox infra
```

The script does this:

- It makes one folder per repo, named `{repo}-{branch}`. In the example: `shinyvox-fix-typo` and `infra-fix-typo`.
- It uses the branch if it exists (locally or on `origin`). If not, it creates the branch from your local `main`.
- It does not change `main`. If a main checkout is behind `origin/main`, is not on `main`, or has uncommitted changes, the script warns you and asks if you want to continue. To update `main` first, answer no and run the command in the warning.
- It writes `{branch}.code-workspace` in the org folder. The workspace shows the branch's worktrees, and always the hub, because the hub holds the context. If the branch changes the hub, you see the hub's worktree. If not, you see the hub's main checkout, labelled `(main)`.
- It prints the next steps, with the paths to use.

## 3. Work on it

1. On the host, open the branch's workspace in the devcontainer:

   1. In VS Code, run **Dev Containers: Open Workspace in Container…**.
   2. Pick `~/Repos/shinyvox/{branch}.code-workspace`.

   After the first time, reopen it from **File → Open Recent**.

   From here to the end of part 3, you are in the devcontainer.

2. In the devcontainer, open a terminal (**Terminal → New Terminal**) and start Claude Code in the worktree:

   ```sh
   cd /workspaces/{repo}-{branch}
   claude
   ```

   - Do not use `claude --worktree`. It puts the worktree in the wrong place.
   - To move a session that is already running, tell it to enter the worktree. Claude Code may ask you to approve the path.
   - The first session in each repo asks you to trust it. Accept, or the hub's rules (imported by the repo's `CLAUDE.md`) are not loaded. Once per repo covers all its worktrees.

3. Make the change, or tell Claude Code what to change.

4. Commit and push in each worktree, and open a PR in each repo. Never push to `main`.

To work on the host and not in the devcontainer, open the workspace with `code ~/Repos/shinyvox/{branch}.code-workspace`, and use `~/Repos/shinyvox` where the steps say `/workspaces`.

## 4. Finish

When the branch is merged, close its VS Code window. Then, on the host, remove its worktrees and workspace. Git refuses if a worktree has uncommitted changes. The branch is kept.

```sh
~/Repos/shinyvox/shinyvox/scripts/worktree.sh remove {branch}
```

`scripts/worktree.sh list` shows every worktree in every repo.
