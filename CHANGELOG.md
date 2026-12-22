# Changelog

All notable changes to golden-skills are recorded here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/). All four plugins (`golden`, `golden-audit`, `golden-frontend`, `golden-learn`) share one version.

## [Unreleased]

## [0.3.0] - 2026-12-23

### Changed

- **Models fit the harness.** The skills recognise where they run (Claude Code, OpenCode, Codex, Cursor, Gemini CLI or another), find which models are available there and offer only those. Roles and `Model:` lines name a tier, strong or everyday, instead of Opus or Sonnet. `MODELS.md` records the harness; an existing file without that line is read as Claude Code. See `docs/install.md`.
- **Questions use the question tool of the current harness**, not only `AskUserQuestion`, and fall back to numbered text where there is none.

## [0.2.0] - 2026-12-22

### Added

- `docs/install.md`: an Updating section with the update command for each install route.
- **Design check before code.** `/blueprint` and short `/shape` send the design to a fresh agent before approval. Every risk that holds is shown to the owner in plain language with its consequence.
- **Interfaces are compiled before they are approved.** `/blueprint` typechecks the domain interfaces as stubs in a throwaway worktree; `/build` starts from the patch that compiled.
- **Models, reasoning and window per kind of work.** The first command offers standard settings or your own choice and saves it in `.scratch/<name>/MODELS.md`. See `docs/install.md`.
- **Critical pieces go to a stronger model.** Subagents for them start on Opus with high or max reasoning; when the session itself does the work, the agent offers a separate agent or a switch of the session.

### Changed

- **Questions to the owner** go through the question dialog (`AskUserQuestion` in Claude Code), with what the user will see, options and a recommendation, in plain language and without internal codes. Rounds are at most 4 questions. Chat summaries follow the same rule, and `ACCEPTANCE.md` puts the words first and the ID last.
- `/review-code` automatically repeats the review of the fixes with a fresh subagent, up to three rounds, instead of one round with a re-check.
- `/build` and `/review-code` raise a blocker as soon as it appears instead of at the end of the wave or the review.
- `scripts/validate.sh` checks that all shared reference copies are identical, not only `tasks-queue.md`.

## [0.1.2] - 2026-12-20

### Added

- A `README.md` in each plugin folder (skills, install, what the plugin runs), as Anthropic's plugin directory requires.

### Changed

- `LICENSE` is now the plain MIT text, so GitHub detects it. The notices of Matt Pocock's and Addy Osmani's projects moved to `NOTICE.md`, with their full license texts.

## [0.1.1] - 2026-12-20

### Fixed

- Five skills (`tdd`, `codebase-design`, `fix`, `retro`, `tour`) had unquoted `: ` in their frontmatter `description`. Strict YAML parsers, such as the one in `npx skills`, skipped them. The values are now quoted.
- `scripts/validate.sh` now fails on unquoted frontmatter values containing `: ` or ` #`.

## [0.1.0] - 2026-12-20

First public release.

### Added

- **Core plugin `golden`** (14 skills):
  - Commands: `/wayfinder`, `/shape`, `/blueprint`, `/build`, `/review-code`, `/tidy`, `/prove`, `/pr`, `/diagnose`, `/fix`, `/retro`.
  - Disciplines: `tdd`, `codebase-design`, `domain-and-adr`.
- **Optional modules**, installed separately; the core never depends on them:
  - `golden-audit`: `/secure`, `/perf`, `observability`.
  - `golden-frontend`: `frontend-ui`, `browser-testing`.
  - `golden-learn`: `/explain`, `/wait-what`, `/tour`.
- Four paths (bug, small feature, medium feature, large project) with two human gates per feature: Gate 1 (design) and Gate 2 (acceptance).
- One `TASKS.md` queue on every path. A small feature gets one too: `/shape` short mode writes the mini-spec as package P1.
- Packaging:
  - Claude Code marketplace (`.claude-plugin/marketplace.json`) with four plugins.
  - Codex plugin manifests (`.codex-plugin/`, `.agents/plugins/marketplace.json`).
  - Install notes for `npx skills`, Gemini CLI and manual copy.
- Docs:
  - `PAPER.md`: the manifesto.
  - One page per skill in `docs/skills/`, with what it borrows from Matt Pocock and Addy Osmani.
  - `docs/install.md`.
- `scripts/validate.sh`: structural checks for names, links, skill independence, shared copies and manifests.

[Unreleased]: https://github.com/mikaevnikita/golden-skills/compare/v0.3.0...HEAD
[0.3.0]: https://github.com/mikaevnikita/golden-skills/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/mikaevnikita/golden-skills/compare/v0.1.2...v0.2.0
[0.1.2]: https://github.com/mikaevnikita/golden-skills/compare/v0.1.1...v0.1.2
[0.1.1]: https://github.com/mikaevnikita/golden-skills/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/mikaevnikita/golden-skills/releases/tag/v0.1.0
