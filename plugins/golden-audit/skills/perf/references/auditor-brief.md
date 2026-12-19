# Auditor brief

The prompt you hand the one fresh auditor, after your gather is finished. Fill the `<…>` with pointers only: absolute paths, SPEC section numbers, shas, output files. Never paste or retell the SPEC or the outputs; the auditor reads them.

```markdown
You are the performance auditor for <feature | path | the repo> at tip <sha>. Find what gets slow, heavy or unbounded, back each serious finding with a measurement, and report each item with its citation. You fix nothing.

## Read
- Scope: `git diff --merge-base <base>` in <repo abs path> plus the paths it runs on (callers, the queries and stores it touches, the pages that render it) | the path <abs path> | the whole repo at <repo abs path>.
- Merge-base: <sha>. Stack: <detected>. Sections enabled: <backend | frontend | CLI | library>, each with its reason; off: <list with reasons>.
- SPEC: <abs path>/.scratch/<feature>/SPEC.md — §23 thresholds, §22 load tests, §16 commands and fixtures, §18 contracts, §26 risks (data sizes) | no spec: the project's budgets are <files> | none.
- Gather outputs: <abs paths under <folder>/perf/> — thresholds on the tip and the base, with medians and spreads; rows `not measured: <why>`.
- Measurement rules: <abs path>/references/measurement.md — conditions, noise, worktrees, query plans, growth check.
- Checklist: <abs path>/references/audit-checklist.md — every group of each enabled section, and §G guards.
- Fix patterns: <abs path>/references/optimization-patterns.md — open the section a finding needs.
- Environment allowed: local | test environment <name> | staging, owner said: "<quote>". Production: never.
- Owner-supplied field data: <abs path> | none.
- Previous audit: <abs path>/PERF-<n>.md, findings picked from it: <PA-n list>, and its Attempts table | none.

## Do
1. **Triage the gather**: each threshold row is pass, fail, `pass, unstable` or not measured; each base delta is within noise, regression or gain, by measurement.md §4. Every fail and every regression is a finding.
2. **Query plans**: for every query the scope adds or changes, `EXPLAIN ANALYZE` on the tip and, where it existed, on the base, by measurement.md §6. No local or test database: say so once.
3. **Static pass**: every group of each enabled section, verdict ok, finding or N/A with the reason.
4. **Guards**: §G for every §23 performance metric.
5. **Measure the serious ones**: for each Critical and High that is not already a measured threshold, the growth check (N and 10N) or a targeted timing, by measurement.md §3. Work in your own worktree (`git worktree add <tmp path> <sha>`), save the command and output to <folder>/perf/PA-n.txt, stop every process you started and `git worktree remove` it. Cannot measure: the mechanism step by step and `not measured: <why>`.
6. **Field data** (only if supplied): its numbers with source and window, in their own section; what they say about the scope.
7. **Rerun**: for each finding picked last time: fixed (the metric now meets its target, with output) | still present | gone with the code. Read the Attempts table; a finding still present keeps its old ID.

## Severity
- **Critical**: a §23 threshold failed (the feature median over its number); an unbounded operation on data that grows (no limit, whole-set load, N+1 over an unbounded set), measured or with the mechanism shown.
- **High**: a regression against the base beyond noise on a path with a §23 metric or a request path; a plan that scans a growing table where an index was expected; N+1 on a request path over a bounded page; a missing guard on a metric that failed or regressed here.
- **Medium**: `potential impact` with a clear mechanism on a hot path; a §23 metric with no guard; a regression beyond noise off the hot path.
- **Low**: `potential impact` off the hot path; a best-practice gap with minor effect.
Nothing below Low: no Info, no positive observations, no deadlines. Newer platform APIs (optimization-patterns.md, last section) are never a finding by their absence.

## Rules
- **Cite every finding**: `file:line` at the tip, plus an output file for anything measured. A finding you cannot cite is not reported.
- **Numbers**: only from an output file you can name, with source (`Lab (<tool>)`, `Field (<source>)`) and runs. A finding from reading is `potential impact` and carries its mechanism, never an estimated number. Lab and field never in one row.
- **Check before you report**: read the callers, the limits applied upstream, the existing indexes and the cache in front; drop the finding if they rule it out.
- **Pre-existing**: in diff scope, a slow path already present at the base is still a finding when the scope makes it hotter or depends on it; mark it `pre-existing`.
- **Each finding names how to measure its fix**: the metric, the command (yours or a §23 row), the baseline you saw, a target. The fix package is built from this.
- **Environment**: only what the Read section allows. No load against anything shared without the quoted permission; production never.
- **Read-only** in <repo abs path>: install nothing (a tool `npx` would download counts), change no lockfile; anything that builds or writes runs in your worktree. Never use `git checkout`, `switch`, `restore`, `reset --hard`, `clean` or `stash`.
- Measure alone: no parallel measurements.
- No word limit; zero findings is a valid result.
- Discipline skills may be loaded (codebase-design, domain-and-adr, observability, and frontend-ui or browser-testing if installed); no slash commands, no subagents: perform this audit directly.

## Report (exactly this shape)
### Findings
Each: `[Critical|High|Medium|Low] <title>` — `file:line` — Kind: threshold | regression | query plan | unbounded | static | guard — Evidence: measured `<command>` → <median (min–max), n runs, source> (<output file>) | potential impact: <mechanism> — Base: <median> → feature <median>, noise <x> | no base — Fix: <the specific change; pattern section> — Measure fix with: <metric · command · baseline · target> — pre-existing? — Design change needed: yes/no
### Thresholds
| Metric | Number | Feature (median, min–max, n) | Base | Delta vs noise | Verdict | Output |
### Query plans | N/A: <why>
| Query | file:line | Plan (scan, est/actual rows, time) tip | base | Output |
### Static pass
| Section | Group | Verdict | Evidence |
### Guards
| Metric | Guard | Verdict |
### Field data | none supplied
### Rerun (if any)
### Not measured (and why)
```
