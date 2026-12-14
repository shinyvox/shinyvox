# ShinyVox

ShinyVox is a voice-practice app with improv roots. It starts with two modes:

1. **Monologue mode**: the app gives you a random word, and you perform a monologue inspired by it.
2. **Initiation mode**: the app plays a monologue, and you come up with a scene initiation based on it.

## Getting started

**New here? Follow [Getting started](docs/getting-started.md).** It takes you step by step from nothing to a pull request:

1. Install the tools.
2. Clone this repo and run `scripts/setup-org.sh`.
3. Create a GitHub token for the devcontainer.
4. Open the code in the devcontainer, and log in to GitHub and Claude Code.
5. For each change: create a worktree, work in it, open a pull request.

The rest of this section is for finding your way around.

### Repos

[Repository index](docs/repos.md). This repo is the hub. It contains high-level and cross-cutting concerns. It hosts the issue-tracker, and shared Claude Code setup. Component repos sit beside it, in the same org folder.

### Documentation

[Documentation index](docs/index.md). The hub holds what cuts across repos (principles, the glossary, decisions that affect several repos) in general terms, and points to the repo responsible for the detail. Each repo's README says what it owns, and should also contain a reference back to the hub.

### Developer environment

[Developer environment](docs/dev-environment.md). The hub assumes an opinionated VSCode development container hosting Claude Code.

## Contribution policy

This is a portfolio project demonstrating a software factory. Humans are welcome too: raise an issue with your idea or contribution.
