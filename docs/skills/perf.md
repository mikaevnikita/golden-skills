# /perf

> Package: `golden-audit`  ·  Invocation: owner command

A performance audit of a feature branch or a path. The performance lens in /review-code reads the diff and takes numbers as given; /perf measures. It runs the SPEC §23 thresholds several times, runs the same commands on the base for a regression delta, checks query plans, does a static pass per stack and checks each metric has a regression guard. The result is one page, `PERF.md`, where every number has its command and raw output. It is optional: it runs after /build or /review-code and before /prove, or on any module. It fixes nothing.

## When to use

- The design set thresholds (§23) or approved a load test (§22).
- New queries, loops over growing data, bundle-heavy UI work.
- Before /prove, for measured "before → after" numbers, on a feature or after /fix on a bug (findings then go to /fix).
- To audit a module against the project's own budgets (`/perf src/search`).

**Not for:** "why is X slow", a production slowdown or a regression to bisect (/diagnose); a diff-level read (/review-code).

## How it works

1. **Scope.** Feature mode: the diff from the merge-base plus the callers, queries and pages it runs on. Path mode: the project's budgets replace §23; no base comparison unless the owner names a ref.
2. **Entry gate.** Clean tree, HEAD sha recorded. Local or test environment; staging only on the owner's "staging ok"; production never.
3. **Gather.** This session detects the stack and the tools already present (an `npx` download does not count), runs each §23 command after a warm-up (5 runs by default), and records median and min–max. The base is built in a separate worktree, never by switching the owner's checkout; runs are interleaved and a delta counts only beyond noise.
4. **Audit.** One fresh subagent runs `EXPLAIN ANALYZE` where a local DB exists, walks the stack checklist, checks a guard for every metric and backs Critical and High with a measurement (N vs 10N).
5. **Verify.** Every citation is opened and every number recomputed from its raw file. A static finding stays `potential impact`, never a guessed number. Owner-supplied field data gets its own section.
6. **Write and stop.** `PERF.md` with IDs `PA-n`, `Status: awaiting owner`; Critical = a failed threshold or an unbounded operation on growing data. The owner reads this page and picks.
7. **Owner's answer.** Picked findings become one `TASKS.md` package with `Perf:` lines (metric, baseline, target, command) and a `Keep/revert:` line; `Tests:` names a red guard (query count, limit, size check), or `No test: <why>` for timing only. Design changes escalate to /blueprint; infrastructure is "Owner does".

## Inputs and outputs

| Reads | Writes |
|---|---|
| SPEC §23 and §22, the diff or path, project budgets, owner-supplied field data | `.scratch/<feature>/PERF.md` (path mode: `.scratch/perf-<date>/`) with an `## Attempts` table, raw outputs in `perf/`; after the owner's pick, one package appended to `TASKS.md` |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | — | — |
| Addy Osmani | `performance-optimization` | Keep-or-revert (same command, one change, delta against noise), a log of every attempt including reverted ones, a regression guard per metric, patterns in `references/` |
| Addy Osmani | `agents/web-performance-auditor` | Metric honesty (`not measured`, `potential impact`), lab and field apart, detect the stack first, the Critical/High/Medium/Low scale (its Info level dropped) |

**Changed or left out:**
- No optimization loop: /perf audits, /build fixes by the keep/revert line.
- Not web-only: backend, frontend, CLI and library sections.
- No Info level, "positive observations" or deadlines.
- The agent never fetches field data; it reads what the owner supplies.
- Base comparison in a worktree and repeated runs are ours.

## See also

- /diagnose — "why is it slow" and production regressions.
- /secure — the matching security audit.
- /prove, /pr — read `PERF.md` for thresholds and "before → after".
