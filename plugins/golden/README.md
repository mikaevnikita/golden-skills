# golden

The core of golden-skills: lightweight SDLC rails for coding agents, with two human gates per feature. A feature goes /shape → /blueprint (Gate 1) → /build → /review-code → /prove (Gate 2) → /pr; a bug goes /diagnose → fix gate → /fix → /review-code → /prove → /pr; a large project starts with /wayfinder. Between the gates the agent works on its own, with executable checks instead of reports.

| Skill | Kind | What it does |
|---|---|---|
| `/blueprint` | command (you run it) | Turn an interviewed SPEC into a technical design (the technical part of .scratch/<feature>/SPEC.md, §14–27), a slicing plan in TASKS.md and draft ADRs, then hold Gate 1 with the owner. |
| `/build` | command (you run it) | Execute an approved .scratch/<feature>/SPEC.md and TASKS.md after /blueprint Gate 1, wave by wave (per package, a fresh tester writes the tests red, then a fresh coder makes them green), or build a small feature in this session after a short /shape. |
| `codebase-design` | discipline (loads when relevant) | Reference vocabulary and rules for the shape of code: deep modules, interfaces, seams, ports, contracts. |
| `/diagnose` | command (you run it) | Diagnose a bug, a regression or a slowdown down to a proved cause and lock it with a red regression test on fix/<bug>, without fixing it. |
| `domain-and-adr` | discipline (loads when relevant) | Domain language and decision records (GLOSSARY.md, ADRs). |
| `/fix` | command (you run it) | Run the approved "Run by: /fix" packages of a bug folder's .scratch/<bug>/TASKS.md. |
| `/pr` | command (you run it) | After /prove: squash the accepted tip into one commit, strip the workflow files and open a self-contained draft PR. |
| `/prove` | command (you run it) | Gate 2 acceptance after /review-code. |
| `/retro` | command (you run it) | Retrospective on a session or a finished feature or fix. |
| `/review-code` | command (you run it) | Review a finished build on fresh eyes after /build, /fix, or a small-feature build. |
| `/shape` | command (you run it) | Interview the owner about a feature or idea until you share one understanding, then capture it as a mini-spec approved in chat and saved to .scratch/<feature>/SPEC.md (short mode) or as the business part of .scratch/<feature>/SPEC.md, written as you go (full mode). |
| `tdd` | discipline (loads when relevant) | Test-first discipline for any change in behaviour. |
| `/tidy` | command (you run it) | Simplify working code without changing its behaviour, in this session. |
| `/wayfinder` | command (you run it) | Chart a large, foggy effort (more than one session, route unclear, several independently testable capabilities) as a map of decision tickets in .scratch/<effort>/, resolve one decision per session, then converge on docs/capability-map.md and a short gate on the map. |

## Install

```bash
claude plugin marketplace add mikaevnikita/golden-skills
claude plugin install golden@golden-skills
```

Other harnesses (Codex, Gemini CLI, Cursor, OpenCode and more): see [docs/install.md](https://github.com/mikaevnikita/golden-skills/blob/main/docs/install.md). Each skill has a page in [docs/skills/](https://github.com/mikaevnikita/golden-skills/blob/main/docs/skills/README.md).

## What it runs

The plugin contains only skills: Markdown instructions for the agent. It has no hooks, no MCP servers, no scripts and no network calls of its own, and it collects or sends no data. Working files go to the project's `.scratch/` folder, which stays out of git.

## License

MIT. See [LICENSE](https://github.com/mikaevnikita/golden-skills/blob/main/LICENSE) and [NOTICE.md](https://github.com/mikaevnikita/golden-skills/blob/main/NOTICE.md).
