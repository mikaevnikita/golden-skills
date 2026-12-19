# Changelog

All notable changes to golden-skills are recorded here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/). All four plugins (`golden`, `golden-audit`, `golden-frontend`, `golden-learn`) share one version.

## [Unreleased]

### Added

- `docs/install.md`: an Updating section with the update command for each install route.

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

[Unreleased]: https://github.com/mikaevnikita/golden-skills/compare/v0.1.2...HEAD
[0.1.2]: https://github.com/mikaevnikita/golden-skills/compare/v0.1.1...v0.1.2
[0.1.1]: https://github.com/mikaevnikita/golden-skills/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/mikaevnikita/golden-skills/releases/tag/v0.1.0
