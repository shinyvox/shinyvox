---
group: How we work
summary: "How repos, issues and docs are organised."
---
# Conventions

How repos, issues and docs are organised, for every ShinyVox repo.

- On github, repos are `shinyvox/<component>`, no prefix, created by hand. Example: `shinyvox/infra`.
- All issues live on the hub (`shinyvox/shinyvox`), labelled by component (`mobile`, `extension`, `backend`). Reference them from other repos as `shinyvox/shinyvox#N`.
- Repos sit side by side in the org folder (e.g. `~/Repos/shinyvox/`), with no submodules. `docs/repos.md` lists the repos and their folders. See `docs/dev-environment.md`.

## Work in public

Our repos are public on purpose, so that people can see how we work. When code needs a private value, such as an account ID or an email address:

1. **Declare it in the code.** Give it a name and a description, so that a reader knows what is missing.
2. **Get it with a script.** The script reads the value from the system that owns it, and writes it to a file.
3. **Ignore the file in git.** Anyone with access can make it again, so nobody has to keep or share it.

Put ordinary settings in the code. Do not use this pattern for secrets, such as passwords and API keys: see [credentials.md](credentials.md).

Example: [private values in the infra repo](https://github.com/shinyvox/infra/blob/main/docs/private-values.md).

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
