# CLAUDE.md

Hub for ShinyVox, a voice-practice app: cross-cutting docs, the issue tracker, shared Claude Code setup. Component repos sit beside this one in the org folder (`../<repo>`); `docs/repos.md` lists them.

## Rules

- This repo is public: anything committed here is public, permanently. Never commit sensitive information: real email addresses, tokens, keys, passwords, personal data, or output that might contain them. Use placeholders. If unsure, ask first.
- Never handle credentials.
- Work on a branch and open a PR. Never push to `main`, never merge.
- Start a branch with `wt {branch}` (on the host: `scripts/worktree.sh add {branch}` in the hub). It makes a worktree of every repo. Never use `git worktree add`, `claude --worktree` or Claude Code's own worktree isolation: they put worktrees in the wrong place or miss repos. Remove a branch with `wt rm {branch}`, only when asked.
- Write docs by `docs/conventions.md`.

Start at `docs/index.md`.
