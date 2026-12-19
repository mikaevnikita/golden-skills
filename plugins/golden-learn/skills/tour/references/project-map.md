# Project map

`.scratch/tour/reference/map.md` is the first result of the tour and the page the owner returns to most. Markdown, so Mermaid renders in the IDE preview and agents can read it; no scripts. Build it only from what you open this session; every code claim carries `file:line@sha`.

## Sources, in order

1. `CLAUDE.md`/`AGENTS.md` (the Commands block: `check` first, the run recipe), `README`, `GLOSSARY.md`.
2. The tree (`git ls-files | head`, top-level dirs), manifests (`package.json`, `pyproject.toml`, `go.mod`, …), CI config.
3. ADRs (`docs/adr/` or the repo's location), OpenAPI/ER files.
4. Entry points (main, server bootstrap, routers, CLI, job runners) and the code each mission flow passes through.
5. `git log --oneline -30`, and `git log --since=6.months --format='%an' -- <dir>` per module for Wisdom.

## Template

````md
# Map of <project> @<short sha>, <date>

## In one paragraph
<What the system does, for whom, and its shape: "a monolith with a worker", "three services and a shared DB".>

## Structure
| Path | What lives there | Mission |
|---|---|---|
| `src/billing/` | invoices, numbering | core |
| `src/legacy/` | old export | out of scope |

## Modules and links
```mermaid
flowchart LR
  api[HTTP API] --> billing
  billing --> payments
  billing --> db[(Postgres)]
  worker --> billing
```
<One line per arrow that is not obvious: how they talk (call, queue, DB) and `file:line@sha` where.>

## Key flows
1. **<Flow name, in GLOSSARY terms>**: entry `file:line@sha` → step → step → where it ends (DB write, event, response).
2. …

## Commands
| What | Command | Source |
|---|---|---|
| All checks | `<check>` | CLAUDE.md |
| Run locally | `<recipe>` | CLAUDE.md |
| Tests (all / one file) | … | package.json |
| Lint, typecheck | … | … |
<Mark each command you ran this session ✓ with its result, the rest "not run". A command needing secrets or services you lack: say which.>

## Where to look for what
| Question | Look at |
|---|---|
| Where is a request routed? | `src/http/routes.ts:12@sha` |
| Why is X done this way? | `docs/adr/0007-…` |
| Who knows billing? | RESOURCES.md, Wisdom |

## Where to start
<3-5 numbered steps for this mission: which file to read first, which test to run, which lesson comes next.>
````

## Rules

- **Commands**: prefer the `check` command and the run recipe from `CLAUDE.md`; else the project's scripts. Run only read-only and test commands; never installs, migrations, or anything that writes outside the repo's build output.
- **Mermaid** stays small: modules the mission touches, plus one box per out-of-scope neighbour. More than ~12 nodes → split into an overview and one diagram per area.
- **Navigation, not a tour of everything**: "Where to look for what" answers the questions the mission will raise; add rows as lessons uncover them.
- **Refresh** on resume when cited files changed since the map's sha: update those parts and the sha.
- Later reference pages (a flow cheat-sheet, a glossary extract) go next to it in `reference/`, one per topic, compressed from the lessons.
