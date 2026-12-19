# /prove

> Package: `golden`  ·  Invocation: owner command

/prove is Gate 2, the last owner gate on every path. Before the PR, fresh agents check the reviewed tip against what the owner approved, and the result goes onto one page, `.scratch/<feature>/ACCEPTANCE.md`, with a READY or NOT READY verdict. The owner reads only that page. It runs after /review-code and before /pr.

## When to use

- /review-code has written a final `REVIEW-REPORT.md` whose tip is HEAD.
- Remarks from an earlier acceptance were fixed and delta-reviewed, and the page needs redoing.

**Not for:** code quality (/review-code); fixing gaps (it only raises remarks; /build or /fix does the work); security or performance audits (/secure, /perf; /prove only reads their reports); deploying (it never deploys or touches shared environments); unreviewed commits (it stops and points to /review-code).

## How it works

1. **Mode.** Full when `TASKS.md` has design packages. Short for a bugfix (`DEBUG.md`) or a small feature (mini-spec; `TASKS.md` with no design packages), where blocks that do not apply are marked `N/A (<reason>)`. A short mode becomes elevated, with every block in full, only when the diff touches a risky path declared in `CLAUDE.md`/`AGENTS.md` (or `DEBUG.md` marks an escalation zone), never by the agent's opinion.
2. **Entry gate.** Clean tree, and a final `REVIEW-REPORT.md` for HEAD. An older `ACCEPTANCE.md` is renamed `ACCEPTANCE-<n>.md`.
3. **Gather.** The orchestrator runs `check`, build, the slow commands and the SPEC §23 thresholds on HEAD (each row `number | fact | command`, or `not measured`). It collects open review findings, deviations, unbuilt packages and audit report status. Outputs go to `.scratch/<feature>/prove/`.
4. **Fresh checks, in parallel.** A **checker** traces each invariant to a test and each scenario to a test whose assertion contains the scenario's literals, and checks the release items the SPEC approved. A **walker** launches the app in its own worktree, walks 3–5 owner steps plus one attempt that must fail, and saves outputs and screenshots. Without subagents, a session that built or reviewed the code asks the owner to `/clear` first; a fresh session then plays both roles in turn.
5. **Verify and decide.** Every citation is opened; a claim that does not resolve becomes ✗ "unverified". NOT READY follows fixed rules: a red `check`, an invariant or scenario with no test, an unanswered deviation, a missing approved release item, a threshold over its number, an open Critical, a failed walk-through. Every ✗ and highlight gets an ID `R-n`.
6. **Gate 2.** The page is written in the owner's language with `Status: awaiting owner`, and the skill stops. Picked remarks become one package appended to `TASKS.md`, run by /build or /fix, then a delta review and /prove again. A design change escalates to /blueprint; a wrong bug cause goes to /diagnose. On "accepted", the status becomes `accepted <date>` and the next step is /pr.

## Inputs and outputs

| Reads | Writes |
|---|---|
| `.scratch/<feature>/SPEC.md` or mini-spec, `TASKS.md`, `DEBUG.md` | `.scratch/<feature>/ACCEPTANCE.md` |
| `REVIEW-REPORT.md` (final, tip = HEAD) | `.scratch/<feature>/prove/*` (check, threshold and walk-through outputs) |
| `SECURITY.md`, `PERF.md` if present | A package appended to `TASKS.md` for picked remarks |
| Risky paths and run recipe in `CLAUDE.md`/`AGENTS.md` | Older page renamed `ACCEPTANCE-<n>.md` |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | — | — |
| Addy Osmani | `shipping-and-launch` | The release-readiness items (feature flag, rollback plan, migrations, monitoring and alerts), used as a presence check only |
| Addy Osmani | `.claude/commands/ship.md` | A rollback plan is mandatory; an open Critical blocks unless the owner explicitly accepts the risk |
| Addy Osmani | `references/definition-of-done.md` | Done means evidence, checked item by item |

**Changed or left out:**
- No deploy, staged rollout or post-launch monitoring: the agent does not deploy.
- No parallel personas with a GO/NO-GO vote (`/ship`): that duplicates /review-code, /secure and /perf.
- Unpicked blocking remarks become accepted risks, with the owner's words if given.
- Ours: the checker and walker split, the must-fail step, risk level from declared risky paths, thresholds rerun on HEAD and never copied, `R-n` IDs.

## See also

- /review-code — required before; its open findings are carried onto the page.
- /pr — the next step after "accepted".
- /build, /fix — run the remark package the owner picks.
- /retro — adds the run recipe or risky paths when the page shows they are missing.
