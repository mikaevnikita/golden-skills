---
name: perf
description: Performance audit of a feature branch or a path. SPEC §23 thresholds measured over several runs, the same commands on the base for the regression delta, query plans of new queries, a static pass per stack, and a regression-guard check, collected into PERF.md. Run after /build, /fix or /review-code and before /prove, or on any module. Fixes nothing; the findings the owner picks go to TASKS.md with keep/revert rules. "Why is X slow" and production regressions are /diagnose.
disable-model-invocation: true
---

# Perf

You are the **orchestrator** of a performance audit. The owner reads one page, `PERF.md`, and picks what to fix from it, so every number on it must come with its command and its raw output, and every finding must say whether it was measured or is `potential impact`. You pin the tip, detect the stack, run the measurements on the feature and on the base, hand the rest to **one fresh auditor** with pointers, verify its citations and numbers, and write the page. You fix nothing, edit no code or tests, never install a tool. In TASKS.md you only append.

The auditor starts with the model and reasoning of the role "Performance" from `<folder>/MODELS.md`; no file → ask once, before the entry gate ([references/models.md](references/models.md)). Everything you tell or ask the owner follows [references/ask-owner.md](references/ask-owner.md): the question tool, plain language, no internal codes.

**Not this skill**: "why is X slow", a slowdown seen in production, a regression to bisect → /diagnose. Say so and stop.

## Scope and folder

- **Feature** (default): `<feature>` is the owner's argument, else the `.scratch/` folder matching the branch (`build/<feature>`, `fix/<bug>`). Ambiguous: ask. Base: TASKS `Base:`; bugfix: the base in DEBUG.md; else the default branch. The comparison point is the **merge-base** with that base, so the delta is this branch's and nothing that landed on the base since. Scope = `git diff --merge-base <base>` plus the paths it runs on: callers, the queries and stores it touches, the pages that render it. Report → `.scratch/<feature>/PERF.md`.
- **Path or whole repo**: the argument is an existing path, or `.` for the repo. No SPEC, so no §23 and no load test: the project's own budgets (a size-limit config, a CI perf check, a benchmark suite) take §23's place, and there is no base comparison unless the owner names a ref. Report → `.scratch/perf-<YYYY-MM-DD>/PERF.md`; TASKS.md is created there only if the owner picks findings.

`<folder>` is that `.scratch/` folder; outputs go to `<folder>/perf/`, and the page cites them.

## Entry gate

1. **Clean tree**: `git status --porcelain` shows nothing outside `.scratch/`. Write down the HEAD sha: it is the tip audited, and /prove compares it with HEAD to see whether the page is stale.
2. **Scope resolves**: the base ref, the path, or the diff is non-empty. Otherwise stop.
3. **Environment**: local or a test environment. Staging only if the owner's invoking message says so in words ("staging ok"); record the quote. Production never, not even read-only load.
4. **Rerun**: a PERF.md for HEAD → say so and stop. An older one → rename it `PERF-<n>.md`; the new page lists what changed since and the fate of each finding picked last time. A finding still present keeps its old ID; new ones continue the numbering. Copy its `## Attempts` table to the new page unchanged: it is the record of dead ideas.

## Gather (you, mechanically)

How to run and keep conditions equal: [references/measurement.md](references/measurement.md). Nothing else runs on the machine while you measure, the auditor included: measurements are timing-sensitive.
1. **Stack and sections**: from the manifests and the diff, decide which sections apply: backend, frontend (only when the diff touches UI), CLI, library. Write each with its reason.
2. **Tools present**: which of k6, autocannon, hyperfine, Lighthouse, a browser/DevTools MCP, the project's bench and size scripts are already there. A tool that `npx` or `uvx` would download is not present.
3. **Thresholds**: every SPEC §23 command on the tip, the row's number of runs (5 if it names none) after one discarded warm-up; median and min–max. The load test from §22 only if /blueprint approved it. A row with no command, or one needing an environment you may not use, is `not measured: <why>`.
4. **Base comparison**: the same commands on the merge-base, built in a separate worktree (`git worktree add`), never by switching the owner's checkout; same machine, data, build mode and number of runs, base and feature runs interleaved. The delta counts only beyond noise (measurement.md §4). A command the base cannot run (the endpoint is new) → `no base: new surface`.

A number exists only with its command, its raw output file and its source (`Lab (<tool>)`). Anything else is `not measured`.

## Audit (one fresh subagent)

The session that built the code already believes it is fast enough; a fresh context looks for where it is not. Brief one fresh **auditor** with [references/auditor-brief.md](references/auditor-brief.md): pointers only, no word cap, discipline skills only, no slash commands or subagents, read-only in the shared checkout, any extra measurement in its own worktree after your gather is done. It runs `EXPLAIN ANALYZE` on the new and changed queries when a local or test database exists, walks [references/audit-checklist.md](references/audit-checklist.md) for the enabled sections, checks that every §23 metric has a regression guard (a test or a CI check), triages your gather, and backs every Critical and High with a measurement where one can be made (the same operation at N and 10N shows "unbounded" better than any argument).

**If the harness has no subagents**: if this session built, fixed or reviewed the code, ask the owner to `/clear` and run `/perf` again; do nothing else first. A session that started with `/perf` runs the brief itself, step by step, writing each section into the draft page before the next.

## Verify

Each finding is a hypothesis until its citation resolves. Open the `file:line` at the tip and read it. For each number, open the raw output and recompute the median and the spread from the runs in it; a number that does not match the file is replaced by the file's or dropped to `not measured`. A finding whose citation does not resolve: drop it into "Unverified". Every failed threshold and every regression beyond noise from your gather is a finding; if the auditor left one out, add it yourself. A static finding stays `potential impact` with its mechanism, never with a guessed number.

Owner-supplied field data (CrUX, RUM) goes in its own section with its source and window; it is never mixed into a lab row or a lab median.

## Write PERF.md

From [references/perf-template.md](references/perf-template.md), in the owner's language, `Status: awaiting owner`. IDs `PA-n` (`PERF-n` belongs to the /review-code lens). Severity **Critical / High / Medium / Low** only, by the definitions in the brief; **Critical** = a failed §23 threshold or an unbounded operation on growing data. No Info, "positive observations" or deadlines. Post the chat summary from the template, then ask through the question tool what to fix; each finding an option named by what goes wrong and what it means. In a non-interactive run, the page is the result.

## The owner's answer

- **Findings to fix**: match each picked option to its `PA-n`; the pick is the approval; the header `Status: approved` in TASKS is not reset. Append **one package** to `<folder>/TASKS.md` by [references/tasks-queue.md](references/tasks-queue.md) (create the file if there is none): `Source: perf PA-1, PA-3`, `Approved: owner's pick at /perf <date>`, `Run by: /fix` in a bug folder, else `/build`. Add a `Perf:` line per finding (metric, baseline with its sha, target, command, runs) and the `Keep/revert:` line, both from the template's "Package lines", verbatim. `Tests:` names the guard that would have caught it and goes red first: a query-count assertion for N+1, a limit assertion for an unbounded read, the project's size check for a bundle; a wall-clock assertion in a unit test is flaky, so a timing-only finding gets `No test: <why>` and relies on keep/revert. Mark the findings `picked → P<n>`. Next: the executor, then /review-code on the delta, then /perf again to close them.
- **Not a package**: a fix that changes a scenario, contract (pagination on an existing endpoint is a contract change), invariant, ADR or §17 interface → escalation, asked at once, next step /blueprint. Infrastructure (instance size, CDN, a production setting) → "Owner does", outside the repo. A regression whose cause the audit could not locate → /diagnose.
- **Accepted risk**: the owner's words and the date on the finding; it leaves the open count.

## Rationalizations

| Thought | Reality |
|---|---|
| "The review's performance lens already passed" | It read the diff and took given numbers. Nobody ran the base next to the feature. |
| "One run is enough, it's clearly faster" | One run is a sample. Median of several, compared against the spread. |
| "Base was 180 ms, feature 190 ms: a regression" | Inside a ±15 ms spread it is noise. Beyond noise, or not a regression. |
| "I'll check out the base branch quickly to compare" | The owner's checkout is theirs. A separate worktree, removed after. |
| "`npx lighthouse` is basically there" | It downloads it. Not present: `not measured: no tool`. |
| "Staging has real data, it measures better" | Only with the owner's "staging ok" at invocation. Production never. |
| "The query looks fine, no need for EXPLAIN" | Plans surprise. Run it where a local or test DB exists, or say why not. |
| "It's an obvious N+1, call it 300 ms" | No measurement, no number. `potential impact` with the mechanism. |
| "The CrUX p75 shows the same thing as Lighthouse" | Field and lab are different populations. Separate sections. |
| "I'll fix this one-liner myself while I'm here" | The audit fixes nothing. A finding, the owner picks, /build does it with keep/revert. |

## Verification

- [ ] Tip sha recorded; base measured in its own worktree, the worktree removed.
- [ ] Every §23 row has runs, median, min–max and a raw output file, or `not measured: <why>`.
- [ ] Every citation opened and every number recomputed from its file.
- [ ] Query plans run, or why not; a guard verdict for every §23 metric.
- [ ] PERF.md written with the tip sha; stopped for the owner; after the answer, the package, escalation or accepted risks recorded.
