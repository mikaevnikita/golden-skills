# /retro

> Package: `golden`  ·  Invocation: owner command

/retro is the only way lessons flow between runs. It looks back at a session, or a finished feature or fix, finds the moments the agent struggled, and proposes changes to the agent's **environment**, not its code: checks, pointers, coding standards, reviewer rules, steering, tools and access. It only proposes, ordered by severity, and applies what the owner picks. It is optional: after /pr, or after any hard session.

## When to use

- A session was hard: many retries, escalations, reverts, or a mistake that slipped past review.
- /pr is done and the build is still fresh ("Next: /retro").
- `ACCEPTANCE.md` said `not walked: <why>` or `risky paths: not declared`.
- The same bug or the same review comment shows up in more than one merged PR.
- `CLAUDE.md`/`AGENTS.md` has grown past about 40 lines or is being ignored.

**Not for:** fixing the code the session produced (/fix or /build); remembering what happened (it stores nothing); a smooth session, which teaches little.

## How it works

1. **Sources.** By default, the current session. After `/clear`, or for work spread over several sessions and subagents, the owner points it at the logs, and it reads all of them, middle included: the struggles sit in the middle. Then the workflow's record (`.scratch/<feature>/` artefacts, the branch's `git log`, recently merged PRs and their review comments) and the environment as it is now (`CLAUDE.md`/`AGENTS.md`, `CODING_STANDARDS.md`, root `REVIEW.md`, `check`, CI, hooks, settings).
2. **Candidates.** It walks eight categories: navigation, automated checks, coding standards, bloated `CLAUDE.md`/`AGENTS.md`, tool economy, no-ops, information access and noisy checks. Each candidate must cite a moment (a tool call, a quote, a `file:line`, a commit, a PR comment); no moment, no candidate, and an empty category stays empty. Each fix is placed by one question, mechanical or judgement: mechanical goes to a check (wire an existing one first), judgement to `CODING_STANDARDS.md`, area rules for the reviewer to root `REVIEW.md`. `CLAUDE.md` gets a line only if, without it, the agent errs from the first step and no tool catches it. Removal is a candidate too.
3. **Report.** Severity is cost times the likelihood of recurrence, not loudness. Candidates come most severe first, in plain prose: moment, fix, where, cost, recommendation. Then it stops.
4. **Apply the pick.** In this session, by hand. A new check must be green on the current code and red on the session's example before it blocks; if it is red on current code, the owner chooses between fixing the hits (a /build package) and a baseline. Hooks and deny rules are added only as an explicit pick. Every global-file edit gets its own yes. Changes stay uncommitted unless the owner asks. It posts what was applied, with proof.

## Inputs and outputs

| Reads | Writes (only what the owner picks) |
|---|---|
| Session logs (current, or those the owner names) | Checks: lint rules, import rules, tests, wiring into `check` |
| `.scratch/<feature>/*`, branch `git log`, merged PRs and review comments | `CODING_STANDARDS.md`, root `REVIEW.md` |
| `CLAUDE.md`/`AGENTS.md` (repo and global), `check`, CI, hooks, settings | `CLAUDE.md`/`AGENTS.md` lines (Commands, run recipe, risky paths), docs, pointers |
| | Optional hooks and deny rules; nothing written to `.scratch/` |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `retro` | Improve the environment, not the code; seven categories; mechanical goes to a check and judgement to `CODING_STANDARDS.md`; standards belong to the reviewer; an unwired check first; no guardrail is itself a finding; propose only, by severity, owner-invoked; current session by default |
| Matt Pocock | `retro` (docs FAQ) | Try a new check on the repo before it blocks; severity is not loudness; every candidate traced to a moment; no auto-hooks; removals as candidates for the deletion test |
| Matt Pocock | `writing-for-agents` | Condensed into `references/steering-style.md` for any text written into steering files |
| Addy Osmani | `context-engineering` | The `Commands` block (build, test, lint) in `CLAUDE.md`/`AGENTS.md` |

**Changed or left out:**
- No automatic retro on a share of sessions with the agent picking candidates (Matt's `ea`): the owner decides.
- `writing-for-agents` is copied into `references/`, not called as a separate skill, so the skill stays independent.
- No conventions, boundaries or patterns in the rules file (Addy): they load into every session, so they go to checks or standards.
- An eighth category, noisy checks, because Matt's retro does not prune checks.
- Sources fitted to this workflow; the agent applies picked fixes itself.

## See also

- /pr — the usual step before; leaves the branch and `.scratch/` intact for this skill.
- /prove — uses the run recipe and risky paths this skill proposes.
- /review-code — reads `CODING_STANDARDS.md` and root `REVIEW.md`, which this skill extends.
