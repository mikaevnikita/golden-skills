# Installation

golden-skills ships as four packages. Install the core; add a module only when a project needs it.

| Package | Skills |
|---|---|
| `golden` (core) | wayfinder, shape, blueprint, build, review-code, tidy, prove, pr, diagnose, fix, retro · disciplines: tdd, codebase-design, domain-and-adr |
| `golden-audit` | secure, perf, observability |
| `golden-frontend` | frontend-ui, browser-testing |
| `golden-learn` | explain, wait-what, tour |

The core works without any module. Pick one install method per agent: installing the same skills twice gives you every skill twice.

## Claude Code

```bash
claude plugin marketplace add mikaevnikita/golden-skills
claude plugin install golden@golden-skills
# optional modules
claude plugin install golden-audit@golden-skills
claude plugin install golden-frontend@golden-skills
claude plugin install golden-learn@golden-skills
```

Commands answer to the bare name (`/build`) and to the namespaced one (`/golden:build`). None of the names collides with a Claude Code built-in command or bundled skill (checked against Claude Code 2.1.353).

## Codex

The repo carries `.agents/plugins/marketplace.json` and a `.codex-plugin/plugin.json` per package.

```bash
codex plugin marketplace add mikaevnikita/golden-skills
```

Then run `codex`, open `/plugins`, switch to the `golden-skills` tab, install `golden` plus any module, and start a new session. Update later with `codex plugin marketplace upgrade golden-skills`.

## Any agent with Agent Skills support (Cursor, OpenCode, Windsurf, Amp, Pi, …)

```bash
npx skills@latest add mikaevnikita/golden-skills -a <agent>
```

The installer lists all 22 skills; take the core ones and the modules you want.

## Gemini CLI

```bash
gemini skills install https://github.com/mikaevnikita/golden-skills.git --path plugins/golden/skills
# optional modules
gemini skills install https://github.com/mikaevnikita/golden-skills.git --path plugins/golden-audit/skills
```

## Manual

Copy `plugins/<package>/skills/<skill>/` folders into your agent's skills directory (for example `.claude/skills/`, `.opencode/skills/`, `~/.codex/skills/`). Each folder is self-contained.

## Updating

Every route pulls the latest release from this repository. Changes are listed in [CHANGELOG.md](../CHANGELOG.md).

```bash
# Claude Code (restart afterwards)
claude plugin marketplace update golden-skills
claude plugin update golden@golden-skills
claude plugin update golden-audit@golden-skills      # and any other module you installed

# Codex
codex plugin marketplace upgrade golden-skills

# npx skills (Cursor, OpenCode, Windsurf, Amp, Pi, …)
npx skills@latest update
```

- **Claude Code auto-update:** `/plugin` → Marketplaces → golden-skills → enable auto-update. It is off by default for third-party marketplaces.
- **Gemini CLI:** run the install command again.
- **Manual:** `git pull` in your clone and copy the skill folders again.

## Project setup the skills expect

- One aggregate `check` command (lint, types, tests, architecture imports) named in `CLAUDE.md`/`AGENTS.md`; `/blueprint` proposes it if missing.
- `.scratch/` in `.gitignore`.
- `GLOSSARY.md` at the root (the first skill that agrees a term creates it).
- Recommended environment settings, not required by any skill: auto mode or a permissive allowlist, sandboxing, deny rules for destructive git commands and for reading secrets. `/retro` can propose an optional enforcement layer.

## Checking the package

```bash
scripts/validate.sh          # names, links, skill independence, shared copies, manifests
claude plugin validate .     # Claude Code marketplace and plugin manifests
```
