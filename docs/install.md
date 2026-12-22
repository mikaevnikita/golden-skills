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

## Models, reasoning and window

The first command of a feature, bug or audit recognises the harness it runs in, finds which models you have there, and asks which should do the work. It offers only models from that list and saves the answer in `.scratch/<name>/MODELS.md`; later commands reuse it. Continue the same feature in another harness and it asks again. The standard settings:

| Work | Model | Reasoning |
|---|---|---|
| Interview, design | strong | high |
| Coding, tests, performance | everyday | medium |
| Review, security | strong | high |
| Acceptance | everyday | high |
| PR | everyday | low |

What each harness allows (checked 2026-12-23):

| Harness | Where the model list comes from | How a subagent gets its model |
|---|---|---|
| Claude Code | the subagent tool; strong is Opus, everyday is Sonnet | per call, automatically |
| OpenCode | `opencode models` | agent files in `.opencode/agents/` |
| Codex | the subagent tool, or you name two from `/model` | per call, or agent files in `.codex/agents/` |
| Cursor | the subagent tool, `agent models`, or you name two from the picker | per call, or agent files in `.cursor/agents/` |
| Gemini CLI | you name two from `/model` | agent files in `.gemini/agents/`; no reasoning setting |
| Any other | the subagent tool, if it lists models | per call if it can; otherwise everything runs on the session's model |

Agent files are created only if you pick an option that says so, and are kept out of git.

**Critical pieces** go to the strong model on high or max reasoning, whatever the table says: where a mistake would lose money or data, open access, could not be undone or would go unnoticed, or where the logic is hard in itself. `/blueprint` gives such a piece its own package and names it on the approval page. In `/build` its subagents start on the stronger model. When the work runs in your own session (`/fix`, a small feature), the agent stops before the piece and offers a separate agent on the strong model, or the commands to switch the session.

Two things a skill cannot do by itself:

- **Your own session.** A skill cannot switch the model it runs on. It tells you the commands once, for example `/model opus` and `/effort high` in Claude Code.
- **The window.** Only Claude Code has a setting for it, one for the session and its subagents: `CLAUDE_CODE_DISABLE_1M_CONTEXT=1`. If you choose the standard 200k, the skill adds it to `.claude/settings.local.json` of the project, and it works from the next session. To go back, remove that line.

## Questions to you

The skills ask through the harness's own question dialog: `AskUserQuestion` in Claude Code, `question` in OpenCode, `ask_user` in Gemini CLI, `request_user_input` in Codex where the mode allows it, Cursor's question tool. Where there is none, the same question comes as text with numbered options.

## Checking the package

```bash
scripts/validate.sh          # names, links, skill independence, shared copies, manifests
claude plugin validate .     # Claude Code marketplace and plugin manifests
```
