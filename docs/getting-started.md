---
group: Start here
summary: "For developers, step by step: set up a machine, then start, work on and finish a branch."
---
# Getting started

This guide is for developers: people who direct Claude Code in the devcontainer. The devcontainer uses your own GitHub account, so what you and Claude Code do there shows as you. For agents that run on their own, see [agentic-enablement.md](agentic-enablement.md#github-access).

It takes you from nothing to a pull request, one step at a time. Do part 1 once. Do parts 2 to 4 for each branch.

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

- A GitHub account that is a member of the `shinyvox` organisation.
- An SSH key on your GitHub account, for git on the host. To check, run `ssh -T git@github.com`.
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

3. On GitHub, create a token for the devcontainer:

   1. Go to **Settings → Developer settings → Personal access tokens → Fine-grained tokens**, and generate a new token.
   2. Set the resource owner to `shinyvox`, not your own account.
   3. Set an expiry.
   4. Give it access to the ShinyVox repos.
   5. Set these repository permissions, and no others:

      | Permission | Access | What it is for |
      |---|---|---|
      | Contents | Read and write | Fetch and push branches |
      | Pull requests | Read and write | Open and review pull requests |
      | Issues | Read and write | Work with issues on the hub |
      | Metadata | Read-only | GitHub adds it for you |
      | Commit statuses | Read-only | Optional: see if CI passed |
      | Actions | Read-only | Optional: read CI logs |

   The token can push to any branch that GitHub does not protect. Never push to `main`.

4. On the host, store the token. On macOS, use the Keychain:

   ```sh
   security add-generic-password -U -a "$USER" -s shinyvox-devcontainer -w
   ```

   Paste the token when the command asks for a password. Do not put the token in the command or in a file. On other systems, use the system's secret store.

5. On the host, start VS Code with the token:

   1. Quit VS Code if it is open. If you do not, it does not get the token.
   2. Run:

      ```sh
      SHINYVOX_GH_TOKEN="$(security find-generic-password -a "$USER" -s shinyvox-devcontainer -w)" code
      ```

   Start VS Code this way each time you work on ShinyVox. To make it shorter, put the command in a shell function.

6. In VS Code, open the org folder in the devcontainer:

   1. Open the command palette (**View → Command Palette…**).
   2. Run **Dev Containers: Open Workspace in Container…**.
   3. Pick `~/Repos/shinyvox/shinyvox.code-workspace`.

   The first time, VS Code builds the devcontainer. Wait until it finishes.

7. In the devcontainer, log in to Claude Code:

   1. In the VS Code window that opened, open a terminal (**Terminal → New Terminal**). If VS Code asks for a folder, pick the hub.
   2. Run `claude`.
   3. Follow the steps to log in. The login stays when the devcontainer is rebuilt.
   4. Claude Code asks if you trust the folder. Accept. If you do not, the hub's rules are not loaded.
   5. Type `/exit`.

8. In the devcontainer, check the setup. In the same terminal, run:

   ```sh
   gh auth status
   /workspaces/shinyvox/scripts/doctor.sh
   ```

The machine is ready when:

- `gh auth status` shows that you are logged in with `GH_TOKEN`,
- `doctor.sh` prints `All checks passed.` in the devcontainer, and
- `claude` starts without asking you to log in.

When the token expires, create a new one and do steps 4 and 5 again.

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

   1. Start VS Code with the token (part 1, step 5), if it is not running.
   2. Run **Dev Containers: Open Workspace in Container…**.
   3. Pick `~/Repos/shinyvox/{branch}.code-workspace`.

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
