# golden-learn

An optional learning module for golden-skills. It helps the owner understand the code the agent wrote: explain one mechanism traced through the real code, re-pitch a message that did not land, or get a guided tour of an unfamiliar project. They change no project code. The core plugin works without this module.

| Skill | Kind | What it does |
|---|---|---|
| `/explain` | command (you run it) | Explain how one mechanism of this system works, traced through the real code, read-only. |
| `/tour` | command (you run it) | Onboard the owner into this project over several sessions: a mission, a starting-level check, a project map, then short HTML lessons with quizzes and exercises on the real repo, kept in .scratch/tour/. |
| `/wait-what` | command (you run it) | Stop: re-pitch the last message that did not land, more simply. |

## Install

```bash
claude plugin marketplace add mikaevnikita/golden-skills
claude plugin install golden-learn@golden-skills
```

Other harnesses (Codex, Gemini CLI, Cursor, OpenCode and more): see [docs/install.md](https://github.com/mikaevnikita/golden-skills/blob/main/docs/install.md). Each skill has a page in [docs/skills/](https://github.com/mikaevnikita/golden-skills/blob/main/docs/skills/README.md).

## What it runs

The plugin contains only skills: Markdown instructions for the agent. It has no hooks, no MCP servers, no scripts and no network calls of its own, and it collects or sends no data. Working files go to the project's `.scratch/` folder, which stays out of git.

## License

MIT. See [LICENSE](https://github.com/mikaevnikita/golden-skills/blob/main/LICENSE) and [NOTICE.md](https://github.com/mikaevnikita/golden-skills/blob/main/NOTICE.md).
