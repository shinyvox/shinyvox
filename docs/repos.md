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
| `shinyvox/infra` | `infra/` | Org-wide infrastructure as code: the AWS organization and access for people, Terraform state, how review policy is enforced on GitHub, and runbooks (aspirational: GitHub teams and their membership, the agent registry, infra CI and the environments) | [README](https://github.com/shinyvox/infra#readme) |
| `shinyvox/secrets` (private) | Outside the org folder | Encrypted staging, prod and infra secrets (aspirational: none stored yet). Agents have no access, so it is never in a folder an agent can see. | [credentials.md](credentials.md#secrets-repo) |
| `mobile`, `extension`, `backend` (planned) | `<repo>/` | TODO | |

## Adding a repo

1. Create it on GitHub under `shinyvox`.
2. Add it to the table above, and to the clone list in `scripts/repos.txt`.
3. Give it a first commit on `main`. A worktree cannot be created from a repo with no commits.
4. Copy `templates/repo/` into it, so it points back at the hub:
   - `CLAUDE.md` imports the hub's (`@../shinyvox/CLAUDE.md`), so every session in the repo gets the hub's rules.
   - `.claude/settings.json` lets sessions read the hub (`additionalDirectories: ../shinyvox`), denies `.env` files, and approves the shared MCP servers.
   - `.mcp.json` lists the shared MCP servers. See [dev-environment.md](dev-environment.md#claude-code).

   `../shinyvox` reaches the hub from the repo's main checkout and from every worktree, because they all sit in the org folder. `setup-org.sh` warns about any repo without the hub import or the hub read access. It does not check `.mcp.json`.
5. Add a folder entry to `org/shinyvox.code-workspace`.
