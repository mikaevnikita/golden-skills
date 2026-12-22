# Contributing to golden-skills

Thanks for helping. Issues and pull requests are welcome.

## What fits

- **Fixes to skills**: a step the agent misreads, a broken link, a rule that contradicts another, a gap a real run fell into.
- **Evidence-backed changes from real use**: the agent cut a corner, faked a test or stalled, and a skill change would have stopped it. Link or quote the run (a transcript excerpt, the artefact, the diff) in the PR.
- **Install notes for another harness**: how to install and run the skills in an agent that supports the Agent Skills format, added to [docs/install.md](docs/install.md).

The bar for a new skill or a new rule is the one in [PAPER.md](PAPER.md): write skills only for a real, recurring pain. A skill is the difference from default behaviour, so a rule the model already follows without it does not belong. When something can be checked by a tool, it belongs in the project's `check` command, not in prose.

## Where things are

```
plugins/<package>/                    golden, golden-audit, golden-frontend, golden-learn
  .claude-plugin/plugin.json          Claude Code plugin manifest
  .codex-plugin/plugin.json           Codex plugin manifest
  README.md                           plugin page for the Claude directory (update its skill table)
  skills/<name>/SKILL.md              the skill itself
  skills/<name>/references/           details loaded on demand
docs/skills/<name>.md                 one page per skill: how it works, inputs and outputs, what it borrowed
docs/install.md                       install notes per harness
.claude-plugin/marketplace.json       Claude Code marketplace
.agents/plugins/marketplace.json      Codex marketplace
scripts/validate.sh                   structural checks
CHANGELOG.md                          release notes
```

## Rules

- **Skill name equals folder name.** The `name:` in `SKILL.md` frontmatter matches `skills/<name>/`, and names are unique across packages.
- **Skills never reference each other's files by path.** A skill may name another skill (`/blueprint`, `tdd`), but it never links into another skill's folder. Each folder must work when copied alone.
- **Shared reference copies stay identical.** Several skills carry the same `tasks-queue.md`, `ask-owner.md`, `models.md`, `harness-models.md` or `design-review.md` in `references/`. Change one, change them all to the same bytes; `scripts/validate.sh` checks it.
- **Talk to the owner by `ask-owner.md`.** Questions go through the question tool of whatever harness the agent runs in, with what the user will see, options and a recommendation, in plain language and without internal codes.
- **The core does not depend on modules.** A core skill may mention a module skill only as optional ("/secure, if installed") and must work without it.
- **Keep `SKILL.md` bodies tight.** The body holds what the model gets wrong without it and the rationalizations it uses to skip steps. Longer material goes to `references/`; textbook material is dropped.
- **Docs and changelog in the same PR.** A change to a skill's behaviour updates `docs/skills/<name>.md`, and every user-visible change adds a line under `## [Unreleased]` in [CHANGELOG.md](CHANGELOG.md).
- **Credit what you borrow.** Material taken from another project goes into the "Borrowed" table of the skill's page, and adapted text keeps its source's license notice in [NOTICE.md](NOTICE.md).
- **Plain English.** Short sentences, no marketing words, no emoji.

## Before opening a PR

From the repository root:

```bash
scripts/validate.sh          # names, links, skill independence, shared copies, manifests
claude plugin validate .     # Claude Code marketplace and plugin manifests
```

Both must pass. If you changed how a skill behaves, run it on a real task once and say in the PR what you saw.

## Pull requests

- One topic per PR, with what changed and why.
- Name the skill in the title when the change touches one, for example `review-code: verify citations before the fixes`.

## Versioning and releases

Versions follow [Semantic Versioning](https://semver.org/), and all four plugins share one version. A release bumps the version in every place it appears, together:

- `plugins/*/.claude-plugin/plugin.json` and `plugins/*/.codex-plugin/plugin.json`;
- every plugin entry in `.claude-plugin/marketplace.json` and `.agents/plugins/marketplace.json`.

The `## [Unreleased]` section of `CHANGELOG.md` then becomes the new version with its date, and the release is tagged `v<version>`.

## License

By contributing you agree that your contribution is licensed under the project's [MIT License](LICENSE).
