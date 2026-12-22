# Models, reasoning and window

One choice per piece of work, made at the first command and reused by the later ones.

## Standard settings

| Role | Who runs as it | Model | Reasoning |
|---|---|---|---|
| Interview, design | /shape, /wayfinder, /blueprint, /diagnose; research subagents | Opus 5.6 | high |
| Coders | coder, fixer, interface materializer, merger, debugger; /fix, a small-feature /build | Sonnet 5.6 | medium |
| Testers | tester | Sonnet 5.6 | medium |
| Performance | /perf auditor, the performance lens | Sonnet 5.6 | medium |
| Reviewers | design reviewer, review lenses, repeat reviewer, refuter | Opus 5.6 | high |
| Security | /secure auditor, the security lens | Opus 5.6 | high |
| Acceptance | /prove checker and walker | Sonnet 5.6 | high |
| PR | /pr | Sonnet 5.6 | low |

Context window: 200k for all.

## Choose once

1. `.scratch/<x>/MODELS.md` exists → use it, say so in one line, ask nothing.
2. Otherwise ask before the work starts, by [ask-owner.md](ask-owner.md): "Which models should do this work?" Show the table above in chat first. Options: **Standard settings (Recommended)**; **Everything on the current model**; **Choose my own**. Say in the first option that it also sets the 200k window for this project and sends critical pieces to Opus on high or max.
   "Choose my own" → one call with four questions: interview and design · coding, tests and performance · review and security · acceptance and PR. The standard setting is first in each; a finer change or another window comes through "Other".
3. Save the answer as `.scratch/<x>/MODELS.md`: the table with the chosen values, the window, the date. If the folder has no name yet, save it when the folder is created. The owner changes it any time by saying so or editing the file.

No live owner: use the standard settings for subagents, save nothing, and say so in the report.

## Critical pieces

Some work is too costly to get wrong on the everyday model. Such a piece goes to a stronger one, whatever its role in the table.

**Critical**: a mistake would lose money or data, open access to the wrong person, could not be undone, or would go unnoticed; or the logic is hard in itself (concurrency, a consistency rule across systems, a non-obvious algorithm). Long or boring work is not critical. Usually it is none or one or two pieces; if most are marked, the marking is wrong.

**Level**: Opus, `high`. `max` when a mistake cannot be undone or would go unnoticed, or when `high` has already failed on it. `max` is slower and uses much more of the owner's limits, so say why.

**Mark it early.** Whoever writes the package adds `Model: opus high | opus max — <why>` to it. A piece that turns out critical later is treated the same from that moment. So is one that failed once on the everyday model: the next attempt goes to the stronger one.

**Run it:**
- **Subagents do the work**: start the piece's tester and coder on the marked level yourself, and tell the owner in one line: `Coupon payment goes to Opus, max reasoning: a mistake here charges customers twice.` If the owner chose "everything on the current model" or their own settings, ask first.
- **This session does the work** (/fix, a small-feature /build) on a weaker setting: stop before the piece and ask, by [ask-owner.md](ask-owner.md). Say which piece it is and what a mistake would mean. Options:
  - **A separate agent on Opus (Recommended)**: only this piece costs more, nothing to switch. It gets pointers to the spec or DEBUG.md, the package, the files it may touch and the command's rules for tests and commits; you check its diff and run the tests yourself, as for your own work.
  - **Switch this session**: give the commands, `/model opus` and `/effort max` (or `high`), end the turn and wait for "go on". After the piece, give the commands to switch back.
  - **Leave it as it is**: cheaper, with the risk named.
  No subagents → only the last two. Already on that level or higher → do not ask.

One answer covers the piece, not the rest of the work. Write what it ran on into the build log or the report.

## Apply

- **Subagents**: pass the role's model and reasoning in the call that starts each one. In Claude Code these are the Agent tool's `model` (`opus`, `sonnet`) and `effort` (`high`, `medium`, `low`). This file is the explicit request for that effort. One subagent with several roles takes the strongest of them. "Everything on the current model" → pass neither.
- **This session**: you cannot switch your own model. When the command itself is a role in the table and the session is not known to match, give the owner the commands once, before the work (a critical piece is the exception, see above): `/model opus` and `/effort high` (their values). Then carry on; do not wait or repeat it.
- **Window**: in Claude Code the 200k window is the variable `CLAUDE_CODE_DISABLE_1M_CONTEXT=1`; it covers the session and its subagents, and there is no per-subagent setting. If it is not set and the owner chose 200k, add `"env": {"CLAUDE_CODE_DISABLE_1M_CONTEXT": "1"}` to `.claude/settings.local.json`, keeping what the file already has. If `git check-ignore` does not list that file, add it to the file `git rev-parse --git-path info/exclude` prints, so the tree stays clean. Say that it works from the next session.
- `opus` and `sonnet` mean the current version of each. If the owner wants an exact version pinned: `ANTHROPIC_DEFAULT_OPUS_MODEL`, `ANTHROPIC_DEFAULT_SONNET_MODEL`. `CLAUDE_CODE_EFFORT_LEVEL`, if set, overrides every reasoning level here: tell the owner.
- **Another harness**: use its own controls, its strongest model for the Opus rows and its everyday coding model for the Sonnet rows. What it cannot set, name in one line and run on the session's settings.
