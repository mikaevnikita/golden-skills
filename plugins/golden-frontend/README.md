# golden-frontend

An optional frontend module for golden-skills. It adds rules for user-facing UI code (component shape, where state lives, design-system use, required screen states, responsive behaviour) and a discipline for seeing and testing what runs in a browser, with any browser tool or none. The core plugin works without this module.

| Skill | Kind | What it does |
|---|---|---|
| `browser-testing` | discipline (loads when relevant) | Seeing and testing what runs in a browser. |
| `frontend-ui` | discipline (loads when relevant) | Rules for user-facing UI code. |

## Install

```bash
claude plugin marketplace add mikaevnikita/golden-skills
claude plugin install golden-frontend@golden-skills
```

Other harnesses (Codex, Gemini CLI, Cursor, OpenCode and more): see [docs/install.md](https://github.com/mikaevnikita/golden-skills/blob/main/docs/install.md). Each skill has a page in [docs/skills/](https://github.com/mikaevnikita/golden-skills/blob/main/docs/skills/README.md).

## What it runs

The plugin contains only skills: Markdown instructions for the agent. It has no hooks, no MCP servers, no scripts and no network calls of its own, and it collects or sends no data. Working files go to the project's `.scratch/` folder, which stays out of git.

## License

MIT. See [LICENSE](https://github.com/mikaevnikita/golden-skills/blob/main/LICENSE) and [NOTICE.md](https://github.com/mikaevnikita/golden-skills/blob/main/NOTICE.md).
