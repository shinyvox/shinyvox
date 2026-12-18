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
- [GitHub CLI](https://cli.github.com/) (`gh`). To check, run `gh --version`.

You also need:

- A GitHub account that is a member of the `shinyvox` organisation.
- An account to log in to Claude Code.

## 1. Set up a machine (once)

1. On the host, log in to GitHub and clone the hub into the org folder:

   1. Run `gh auth login`. Choose **GitHub.com**, then **HTTPS**, then **Yes** to authenticate Git, then **Login with a web browser**.
   2. Run:

      ```sh
      git clone https://github.com/shinyvox/shinyvox.git ~/Repos/shinyvox/shinyvox
      ```

   Use HTTPS addresses for every ShinyVox repo, not SSH. The host and the devcontainer share the repos, and the devcontainer has no SSH key.

2. On the host, run the setup script:

   ```sh
   ~/Repos/shinyvox/shinyvox/scripts/setup-org.sh
   ```

   It clones the other repos and prepares the org folder for VS Code and the devcontainer. It then checks the result. Every line of the check must start with `ok`. If a line starts with `FAIL`, do what the line says, then run the script again. It is safe to run again.

3. On GitHub, create a token for the devcontainer:

   1. Go to **Settings → Developer settings → Personal access tokens → Fine-grained tokens**, and generate a new token.
   2. Set the resource owner to `shinyvox`, not your own account.
   3. Set an expiry.
   4. Under repository access, choose **Only select repositories**. Pick the hub (`shinyvox`) and the component repos, such as `infra`. Do not pick `secrets`, and do not choose **All repositories**, because that includes `secrets`. Agents must have no access to it.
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

4. On the host, open the org folder in the devcontainer:

   1. Open VS Code.
   2. In your user settings, set `dev.containers.gitCredentialHelperConfigLocation` to `none`. If you do not, VS Code shares your host's GitHub login with the devcontainer, and that login has more access than the token.
   3. Open the command palette (**View → Command Palette…**).
   4. Run **Dev Containers: Open Workspace in Container…**.
   5. Pick `~/Repos/shinyvox/shinyvox.code-workspace`.

   The first time, VS Code builds the devcontainer. Wait until it finishes.

5. In the devcontainer, log in to GitHub:

   1. In the VS Code window that opened, open a terminal (**Terminal → New Terminal**). If VS Code asks for a folder, pick the hub.
   2. Run `gh auth login`.
   3. Choose **GitHub.com**, then **HTTPS**, then **Yes** to authenticate Git.
   4. Choose **Paste an authentication token**, and paste the token from step 3. Do not log in with a web browser: that gives the devcontainer more access than the token.

   The login stays when the devcontainer is rebuilt.

6. In the devcontainer, set the name and email that git puts on your commits. In the same terminal, run:

   ```sh
   git config --global user.name "$(gh api user --jq '.name // .login')"
   git config --global user.email "$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')"
   ```

   - These commands use your GitHub login from step 5. The email is your GitHub no-reply address. GitHub links commits with this address to your account.
   - Do not use your real email address. The hub is public, and every commit shows its email address.
   - To check, run `git config --global user.email`. It must end in `@users.noreply.github.com`.
   - If you do not set an identity, `git commit` fails with `Author identity unknown`.

   The identity does not stay when the devcontainer is rebuilt. After a rebuild, do this step again.

7. In the devcontainer, log in to Claude Code:

   1. In the same terminal, run `claude`.
   2. Follow the steps to log in. The login stays when the devcontainer is rebuilt.
   3. Claude Code asks if you trust the folder. Accept. If you do not, the hub's rules are not loaded.
   4. Type `/exit`.

8. In the devcontainer, check the setup. In the same terminal, run:

   ```sh
   gh auth status
   git config --global user.email
   /workspaces/shinyvox/scripts/doctor.sh
   ```

The machine is ready when:

- `gh auth status` shows that you are logged in,
- `git config --global user.email` shows your no-reply address,
- `doctor.sh` prints `All checks passed.` in the devcontainer, and
- `claude` starts without asking you to log in.

When the token expires, create a new one and do step 5 again.

## 2. Start a branch

In the devcontainer, open a terminal and run `wt` with the name of your branch. For example:

```sh
wt fix-typo
```

It does this:

- It makes a worktree of every repo, named `{repo}-{branch}`. In the example: `shinyvox-fix-typo` and `infra-fix-typo`.
- It uses the branch if it exists (locally or on `origin`). If not, it creates the branch from your local `main`.
- It does not change `main`. If a main checkout is behind `origin/main`, is not on `main`, or has uncommitted changes, it warns you and asks if you want to continue. To update `main` first, answer no and run the command in the warning.
- It opens a VS Code window that shows the branch's worktrees, and no main checkouts. The window uses the same devcontainer, so nothing is built again.

To go back to a branch, run `wt` and pick it from the menu. `wt shinyvox` opens the main checkouts.

## 3. Work on it

1. In the branch's window, open a terminal (**Terminal → New Terminal**). Pick the worktree of the repo you want to change.
2. Run `claude`.

   - Do not use `claude --worktree`. It puts the worktree in the wrong place.
   - To move a session that is already running, tell it to enter the worktree. Claude Code may ask you to approve the path.
   - The first session in each repo asks you to trust it. Accept, or the hub's rules (imported by the repo's `CLAUDE.md`) are not loaded. Once per repo covers all its worktrees.

3. Make the change, or tell Claude Code what to change.
4. Commit, push and open a PR in each repo you changed. Ignore the others. Never push to `main`.

## 4. Finish

When the branch is merged, close its VS Code window. Then, in another window's terminal, remove the branch:

```sh
wt rm fix-typo
```

Git refuses if a worktree has uncommitted changes. A branch with commits of its own is kept. In the other repos, it is deleted.

`wt ls` shows every worktree in every repo.

## Work on the host

`wt` is for the devcontainer. On the host, use `~/Repos/shinyvox/shinyvox/scripts/worktree.sh add {branch}`, then open `~/Repos/shinyvox/{branch}.code-workspace` in VS Code.
