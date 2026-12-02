---
group: Start here
summary: "The repos and what each is responsible for."
---

# Repos

Every ShinyVox repo and what it's responsible for. Each repo's README has the detail: what it owns, what it doesn't, and where to start.

| Repo | Responsible for | Start at |
|---|---|---|
| `shinyvox/shinyvox` (this hub) | Cross-cutting principles, terms and decisions; issues; shared Claude setup; the devcontainer | [README](../README.md) |
| `shinyvox/infra` (`repos/infra`) | Org-wide infrastructure as code: GitHub teams and their membership, the agent registry and runbooks, how review policy is enforced on GitHub, infra CI (aspirational: the repo is empty and not yet a submodule) | [README](https://github.com/shinyvox/infra#readme) |
| `shinyvox/secrets` (private, not a submodule) | Encrypted staging, prod and infra secrets (aspirational: none stored yet). Agents have no access. | [credentials.md](credentials.md#secrets-repo) |
| `mobile`, `extension`, `backend` (planned) | TODO | |
