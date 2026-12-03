---
group: Start here
summary: "The repos and what each is responsible for."
---

# Repos

Every ShinyVox repo and what it's responsible for. Each repo's README has the detail: what it owns, what it doesn't, and where to start.

Each repo is cloned into the org folder, beside the hub, in a folder named after the repo (e.g. `~/Repos/shinyvox/infra`). `scripts/setup-org.sh` clones any that are missing.

| Repo | Folder | Responsible for | Start at |
|---|---|---|---|
| `shinyvox/shinyvox` (this hub) | `shinyvox/` | Cross-cutting principles, terms and decisions; issues; shared Claude setup; the devcontainer | [README](../README.md) |
| `shinyvox/infra` | `infra/` | Org-wide infrastructure as code: GitHub teams and their membership, the agent registry and runbooks, how review policy is enforced on GitHub, infra CI (aspirational: the repo is empty so far) | [README](https://github.com/shinyvox/infra#readme) |
| `shinyvox/secrets` (private) | Outside the org folder | Encrypted staging, prod and infra secrets (aspirational: none stored yet). Agents have no access, so it is never in a folder an agent can see. | [credentials.md](credentials.md#secrets-repo) |
| `mobile`, `extension`, `backend` (planned) | `<repo>/` | TODO | |
