# golden-audit

An optional audit module for golden-skills. It adds a deep security audit, a performance audit with measured thresholds and regression deltas, and rules for telemetry in code. The audits fix nothing: they write a report, and the findings you pick go to the feature's TASKS.md queue. The core plugin works without this module.

| Skill | Kind | What it does |
|---|---|---|
| `observability` | discipline (loads when relevant) | Rules for telemetry in code. |
| `/perf` | command (you run it) | Performance audit of a feature branch or a path. |
| `/secure` | command (you run it) | Deep security audit of a feature branch, a path or the whole repo. |

## Install

```bash
claude plugin marketplace add mikaevnikita/golden-skills
claude plugin install golden-audit@golden-skills
```

Other harnesses (Codex, Gemini CLI, Cursor, OpenCode and more): see [docs/install.md](https://github.com/mikaevnikita/golden-skills/blob/main/docs/install.md). Each skill has a page in [docs/skills/](https://github.com/mikaevnikita/golden-skills/blob/main/docs/skills/README.md).

## What it runs

The plugin contains only skills: Markdown instructions for the agent. It has no hooks, no MCP servers, no scripts and no network calls of its own, and it collects or sends no data. Working files go to the project's `.scratch/` folder, which stays out of git.

## License

MIT. See [LICENSE](https://github.com/mikaevnikita/golden-skills/blob/main/LICENSE) and [NOTICE.md](https://github.com/mikaevnikita/golden-skills/blob/main/NOTICE.md).
