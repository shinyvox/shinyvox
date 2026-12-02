---
group: How we work
summary: "How repos, branches, issues and docs are organised."
---
# Conventions

How repos, branches, issues and docs are organised, for every ShinyVox repo.

- Repos are `shinyvox/<component>`, no prefix, created by hand. Example: `shinyvox/infra`.
- All issues live on the hub (`shinyvox/shinyvox`), labelled by component (`mobile`, `extension`, `backend`). Reference them from other repos as `shinyvox/shinyvox#N`.
- Component repos are submodules under `repos/`. Commit inside the component first, then update the pointer in the hub. (aspirational) None added yet: infra joins with the `teams` work.

## Worktrees

People and agent sessions work on several branches at once. Each branch gets its own folder, so nobody edits another's files.

### Guidelines

- The main checkout (`~/Repos/shinyvox`) stays on `main`. Nobody works in it.
- One folder per branch, beside the main checkout: `~/Repos/shinyvox-<branch>`. It is a git worktree of the hub.
- A component gets the same branch name, and only if the work changes it. Its folder (`repos/<component>`) is then a worktree of the component's main checkout, not a new clone, so all its branches and commits stay in one place. Leave other components empty.
- A branch can be checked out in one folder only.
- Create worktrees yourself, with the steps below. Claude Code's own worktrees (`claude --worktree`, the desktop app) go inside the repo under `.claude/worktrees/` and leave components empty.
- Do not put worktrees inside a repo. Editors show every file twice.
- To work with an agent session, open the session's folder.

### Practical steps

The examples use the branch `teams`, which changes infra.

1. **Check the base.** Both main checkouts are on `main`, with nothing uncommitted:

   ```sh
   git -C ~/Repos/shinyvox status
   git -C ~/Repos/shinyvox/repos/infra status
   ```

2. **Create the hub folder,** with a new branch from `main`:

   ```sh
   git -C ~/Repos/shinyvox worktree add -b teams ~/Repos/shinyvox-teams main
   ```

3. **Add each component the work changes,** on the same branch name. If `repos/infra` exists and is empty, remove it first:

   ```sh
   rmdir ~/Repos/shinyvox-teams/repos/infra
   git -C ~/Repos/shinyvox/repos/infra worktree add -b teams ~/Repos/shinyvox-teams/repos/infra main
   ```

4. **Open the folder** in your editor: `code ~/Repos/shinyvox-teams`.

5. **Start Claude Code in the folder:** `cd ~/Repos/shinyvox-teams && claude`. Do not use `--worktree`. To move a session that is already running, tell it to enter `~/Repos/shinyvox-teams`. Claude Code may ask you to approve the path.

6. **Commit and push.** Commit in the component first, then commit `repos/infra` in the hub folder to update the pointer. Push both branches and open a PR in each repo.

7. **To continue a branch that already exists,** leave out `-b`:

   ```sh
   git -C ~/Repos/shinyvox worktree add ~/Repos/shinyvox-teams teams
   ```

8. **When the branch is merged,** remove the component worktree first, then the hub's:

   ```sh
   git -C ~/Repos/shinyvox/repos/infra worktree remove ~/Repos/shinyvox-teams/repos/infra
   git -C ~/Repos/shinyvox worktree remove ~/Repos/shinyvox-teams
   ```

   `git worktree list` shows every worktree. `git worktree prune` removes records of folders that no longer exist.

On a new machine, clone each component on its own into `~/Repos/shinyvox/repos/<component>`. Do not use `git clone --recursive`: it stores the component inside the hub's `.git`, and worktrees made from there break.

## How we document

Docs are layered for progressive discovery. A reader can go from the hub down to the repo that has the detail, only going as deep as they need.

### Guidelines

- Each level gives a short summary of the level below. The detail is in one place. High-level context repeats at each level, to keep the direction clear.
- Cross-cutting policy, decisions, terms and domain knowledge are in the hub.
- We write for people and agents. We aim to write in [ASD-STE100 Simplified Technical English](https://www.asd-ste100.org/): short sentences, active voice, one instruction per sentence, one meaning per word. Use the terms in `docs/domain-language.md`. If you introduce a new term, define it there.
- `README.md` is for people: what the repo owns, what it doesn't, where to start, and a link back to the hub.
- `CLAUDE.md` is for agents. Keep it short. Do not repeat the README. A component repo's `CLAUDE.md` has the rules specific to that repo, and repeats the key rules for every repo (secrets, PRs), so they apply when the repo is cloned on its own.
- Say what doesn't exist. Docs can describe what we intend to build, but must say so where they do.

### Practical steps

When you add or change a doc:

1. **Put the detail in one place.** Put cross-cutting policy, decisions, terms and domain knowledge in the hub's `docs/`. Put everything else in the `docs/` of the repo that implements it.
2. **Add front matter.** Give a `group` and a one-line `summary` of what the doc contains. A folder gets its front matter from its `README.md`.
3. **Regenerate the index.** Run `python3 scripts/render-docs-index.py`. Do not edit the generated tables. (aspirational) The script only covers the hub's `docs/index.md`. Update a component repo's `docs/index.md` by hand.
4. **Check the path from the hub.** Make sure each link on the doc's path exists:

   - Cross-cutting: hub `README.md` → `docs/index.md` → the doc.
   - In a component repo: hub `README.md` → `docs/index.md` → `docs/repos.md` → the repo's `README.md` → its `docs/index.md` → the doc.

   If a cross-cutting doc has detail in a component repo, link to that detail. If the change makes a summary on the path wrong, update it.
5. **Link correctly.** Use relative links in a repo. Use absolute GitHub URLs between repos.
6. **Tag what doesn't exist.** Add `(aspirational)` once per section, and say what is missing. Remove the tag when it exists. Do not tag ADRs.
7. **Update agent rules.** Put a rule for every repo in the hub's `CLAUDE.md`. Repeat key rules (secrets, PRs) in each component repo's `CLAUDE.md`. Put a repo-specific rule in that repo's `CLAUDE.md`.

When you add a repo, give it a `README.md`, a `CLAUDE.md` and a `docs/index.md`. Add it to the hub's `docs/repos.md`.
