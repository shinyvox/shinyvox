---
group: Start here
summary: "Definitions of the terms we use, for the product and for engineering."
---

# Domain language

The ubiquitous language for ShinyVox: the product domain, and how we engineer it (people, agents and the way they work together). Use these terms in docs, code, issues and commit messages. Each term is defined here; where a repo owns the detail, _More in_ points to it.

## Product

**Monologue mode**:
A practice mode: the app gives you a random word, and you perform a monologue inspired by it.

**Initiation mode**:
A practice mode: the app plays a monologue, and you come up with a scene initiation based on it.

**Monologue**:
One performer speaking at length, inspired by a word or idea. In improv, a monologue often seeds the scenes that follow.

**Scene initiation**:
The opening of an improv scene: the first line or lines that establish who the characters are, where they are, or what's happening.

## People and agents

(aspirational) Terms for operators, agents, teams and the agent registry: to be defined with "teams from the registry".

## Environments and credentials

**Host**:
The operator's own machine, outside the devcontainer. The only place credentials are fetched by hand.
_Avoid_: Local, laptop, Mac

**Devcontainer**:
The container where agents (and operators) do day-to-day work. It holds no infrastructure credentials.
_Avoid_: Container, sandbox, workspace

**Hub**:
The `shinyvox/shinyvox` repo: shared Claude setup, issue tracker, and pointers to the component repos, which sit beside it in the org folder.
_Avoid_: Scaffold, monorepo, main repo
_More in_: [README.md](../README.md)

**Org folder**:
The folder that holds the hub, every other ShinyVox repo and their worktrees, side by side (e.g. `~/Repos/shinyvox/`). It is not a repo. It is what a devcontainer or sandbox mounts.
_Avoid_: Workspace, root, monorepo
_More in_: [dev-environment.md: The org folder](dev-environment.md#the-org-folder)

**Break-glass**:
An operator running privileged work from the host (e.g. `scripts/tf.sh`) because CI can't. Rare by design.
_Avoid_: Manual override, emergency access

**Secrets repo**:
The private `shinyvox/secrets` repo holding encrypted secrets per environment. Its existence is public; its contents aren't.
_Avoid_: Vault, secret store
_More in_: [credentials.md](credentials.md#secrets-repo)
