---
name: prove
description: Gate 2 acceptance after /review-code. Fresh checks of the reviewed tip against what the owner approved (invariant → test, scenario → test, a hand walk-through, release readiness, thresholds, open findings), collected into .scratch/<feature>/ACCEPTANCE.md with a READY / NOT READY verdict. The owner accepts or picks remarks to fix. /pr comes next.
disable-model-invocation: true
---

# Accept

You are the **orchestrator** of Gate 2. The owner reads one page, `.scratch/<feature>/ACCEPTANCE.md`, and decides from it alone, so the page must say what was proved and by what, not what the build intended. You pin the tip, run the checks, hand the tracing and the walk-through to **fresh** subagents with pointers, verify their citations, apply the verdict rules, and write the page. You fix nothing, edit no code or tests, and never deploy: a gap becomes a remark the owner can pick. In TASKS.md you only append.

Each subagent starts with the model and reasoning of its role from `.scratch/<feature>/MODELS.md`; no file → ask once, before the gate ([references/models.md](references/models.md)). Everything you tell or ask the owner follows [references/ask-owner.md](references/ask-owner.md): the question tool, plain language, no internal codes.

## Pick the mode

`<feature>` is the owner's argument, else the `.scratch/` folder matching the branch (`build/<feature>`, `fix/<bug>`). Ambiguous: ask.

- **Full**: `.scratch/<feature>/TASKS.md` has `design` packages. Every block of the page.
- **Short (bugfix)**: `.scratch/<bug>/DEBUG.md` exists. Cause, regression test red → green, full `check`, rollback, the repro walked by hand, open items; every other block `N/A (<reason>)`.
- **Short (small feature)**: an approved mini-spec in `.scratch/<feature>/SPEC.md`, TASKS.md with no `design` packages. Each US `Accept:` line → test, full `check`, rollback, walk-through, open items; the rest `N/A (<reason>)`.
- **Risk level** of a short mode is mechanical, never your opinion: read the **risky paths** declared in `CLAUDE.md`/`AGENTS.md`. The diff touches one, or DEBUG.md marks the fix as in an escalation zone → **elevated**: every block in full form, sourced from DEBUG.md or the mini-spec; a release item no approved document covers goes under "Owner confirms", never invented. No risky paths declared → say so in the header ("risky paths: not declared in CLAUDE.md") and stay short.

## Entry gate

All of these, before any subagent starts:
1. **Clean tree**: `git status --porcelain` shows nothing outside `.scratch/`. Write down the HEAD sha: it is the tip under acceptance.
2. **Reviewed tip**: `.scratch/<feature>/REVIEW-REPORT.md` exists with `Status: final` and its "Tip after fixes" is HEAD. Otherwise stop: the next step is /review-code (a delta review if one exists for an older tip). Acceptance of unreviewed commits passes code no fresh reviewer has read.
3. **Rerun**: an ACCEPTANCE.md with `Status: accepted` for HEAD → say so and stop. An older one (after a fix package) → rename it `ACCEPTANCE-<n>.md`; the new page lists what changed since and the fate of each remark picked last time.
4. **Base and diff**: TASKS `Base:`; bugfix: the base in DEBUG.md. Diff = `git diff --merge-base <base>`. Empty or unresolvable: stop here.

## Gather (you, mechanically)

Save every output to `.scratch/<feature>/prove/<name>.txt`; the page cites these files.
1. **Checks on the tip**: `check`, build and the slow commands from SPEC §16 (else `CLAUDE.md` Commands and the project scripts). Red → NOT READY at once; still write the page, the owner should see why.
2. **Thresholds**: every runnable SPEC §23 command, as many times as its row says. Each row ends as `number | fact | command`; a row with no command, or needing an environment you lack, goes to `not measured` with the reason. Never estimate a number and never copy one from an older tip.
3. **REVIEW-REPORT.md**: the open findings, NOT FIXED, OBJECTION, NOT RESOLVED items, the escalations, Prove-It (bugfix), the excluded packages. You collect them so the owner never has to read the review.
4. **Deviations**: SPEC §13 entries marked `(build Q-n)`, the escalations in TASKS and their answers, packages `blocked`/`waiting` (their scenarios are unbuilt scope).
5. **Audits**: `.scratch/<feature>/SECURITY.md` (/secure) and `PERF.md` (/perf) are optional, and so are the skills that write them. Neither report present → one line in "Open": `security/perf audit not run`; a remark only if a risky path in `CLAUDE.md`/`AGENTS.md` that the diff touches requires that audit. A report present → for each: stale (its recorded sha is not HEAD and code changed since: `git diff --stat <sha>..HEAD -- . ':!.scratch'` is non-empty); open Critical; open High; or ok. Highlight only what the design approved: /secure when SPEC §24 has a sensitive area, /perf when §23 has performance thresholds or §22 load tests. Then stale, an open Critical or an open High → highlight (an open High is shown, it does not block alone); one report present and the other missing → `missing` in its line, highlighted only if the design approved it; otherwise list the status in one line. Never run the audits yourself.

## Fresh checks

The session that built or fixed the code wrote its assumptions into it; a fresh context checks what was proved. Start in one turn, in parallel, with [references/briefs.md](references/briefs.md):
- **Checker** (read-only): invariant → test, scenario → test with the scenario's literals in the assertion, release readiness against the approved SPEC §25 items, deviations, the "where to look" files, owner-confirms candidates.
- **Walker**: launches the app in its own worktree with the recipe from the `CLAUDE.md` Commands block (else SPEC §16 "run locally"), walks 3–5 steps the owner would take through the real entry points, plus **one attempt that must fail**, and records commands, outputs and screenshots under `prove/`. No recipe or no launch → `not walked: <why>`, a remark, and a pointer to /retro for the recipe.

**No subagents**: if this session built, fixed or reviewed the code, ask the owner to `/clear` and run `/prove` again; do nothing else first. A session that started with `/prove` plays checker, then walker, by the same briefs, writing each result into the draft page before the next.

## Verify, then decide

Each claim is a hypothesis until its citation resolves: open the test at `file:line` and read the assertion; open the flag, migration or alert rule where it says; read the walker's saved output, not its summary. A claim that does not resolve becomes ✗ with "unverified".

**NOT READY** if any of: `check` or build red; an invariant with no test (a red line, always); a scenario or `Accept:` line with no test, a failing test, or unbuilt; a deviation from the SPEC the owner has not answered; anything the design approved and the tip lacks: a feature flag (or one of its states untested), a passing load test, the planned automated tests, a rollback plan with feasible steps, a reversible migration, metrics, a healthcheck, an alert rule; a measured threshold over its number; an open Critical in REVIEW-REPORT, SECURITY.md or PERF.md; the walk-through or its must-fail step not behaving as the SPEC says. Otherwise **READY**. `not measured`, missing audits and owner-confirms items never block alone; they are shown.

Every ✗ and every highlight gets a remark ID `R-n` on its row. The ID is for the files; the owner picks by what is wrong.

## Write ACCEPTANCE.md

`.scratch/<feature>/ACCEPTANCE.md` in the owner's language, from [references/acceptance-template.md](references/acceptance-template.md), blocks in its order, `Status: awaiting owner`. Every row names its evidence (test file, command output under `prove/`, `file:line`). Post the chat summary from the template, then ask through the question tool: accept, or fix; each remark an option named by what is wrong and what it means. In a non-interactive run, the page is the result: stop there.

## The owner's answer

- **Remarks to fix**: match each picked option to its `R-n`; the pick is the approval; `Status: approved` in SPEC and TASKS is not reset. Append one package to `.scratch/<feature>/TASKS.md` by [references/tasks-queue.md](references/tasks-queue.md) (create the file if there is none): `Source: acceptance R-2, R-5`, `Run by: /fix` in bugfix mode, else `/build`. Record the pick and the package under "Owner's decision". Then /review-code (delta) → /prove.
- **A remark that is not a fix**: one that changes a scenario, contract, invariant, ADR or §17 interface → escalation on the page, asked at once, next step /blueprint; one that shows the bug's cause was wrong → next step /diagnose; one outside the repo (an alert route, a flag-service setting) stays under "Owner confirms".
- **Accepted**: read the owner's intent, do not interrogate. Set `Status: accepted <date>` and post `Next: /pr`. On a NOT READY page, the blocking `R-n` the owner did not pick become accepted risks under "Open", with the owner's words if they gave any.

## Rationalizations

| Thought | Reality |
|---|---|
| "The review already passed, acceptance is a formality" | Review judged the diff. Acceptance proves each approved promise by a test, a command or a walk-through. |
| "The test is named after the invariant, so it covers it" | A name is a claim. Read the assertion; the invariant or the scenario's literal must be in it. |
| "The tests are green, no need to launch the app" | Green tests on an unwired path still ship nothing. Walk it, and try one thing that must fail. |
| "This small fix is low-risk" | Risk comes from the risky paths in CLAUDE.md, not your impression. |
| "I'll quickly fix this gap myself" | Acceptance does not fix. A remark, the owner picks, /build or /fix does it. |
| "The threshold is probably fine" | No command, no number: `not measured`, shown separately. |
| "Monitoring would be good here too" | Only what the SPEC approved is checked. The rest is not invented. |
| "The owner will read REVIEW-REPORT anyway" | They read one page. Every open finding is on it. |

## Red flags

- A push, or a production or shared environment touched.
- A discarding git command (`restore`, `checkout --`, `reset --hard`, `clean`, `stash drop`); temporary worktrees are removed with `git worktree remove`.

## Verification

- [ ] HEAD equals the final review's tip; mode and risk level stated with their source.
- [ ] `check`, build and slow commands run on HEAD; outputs saved under `prove/`; thresholds run or `not measured`.
- [ ] Every citation opened, not taken from a summary; the must-fail step done or `not walked: <why>`.
- [ ] Every ✗ and highlight has an `R-n`; stopped for the owner; after the answer, package, escalation or `Status: accepted <date>` recorded.
