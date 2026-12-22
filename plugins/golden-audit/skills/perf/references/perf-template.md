# PERF.md template

Write `<folder>/PERF.md` in the owner's language, keeping these headings and the header fields: /prove reads `Tip audited` (to see whether the page is stale) and the `Open:` line (to see open Critical and High); /pr takes the kept rows of `## Attempts` as "before → after". Findings are `PA-n`, Critical first. A finding is **open** while its status is `open` or `picked`; `accepted risk` and `fixed` leave the count.

```markdown
# PERF: <feature | path | repo>

Status: awaiting owner | answered <date> · Date: <YYYY-MM-DD> · Tip audited: <sha>
Scope: branch diff <base-ref>, merge-base <sha>..<sha> + paths <modules> | path <path> | whole repo
Stack: <e.g. Node 22 + Fastify + Postgres 16; React 19 + Vite> · Sections: backend ✓ (<reason>) · frontend — (UI not touched) · CLI — · library —
Environment: local | test <name> | staging, owner: "<quote>" · Conditions: <CPU, runtime, data size, build mode>
Previous audit: PERF-<n>.md (tip <sha>) | none

## Summary
Open: Critical <n> · High <n> · Medium <n> · Low <n> · Accepted risks: <n>
Thresholds: <n> pass · <n> fail · <n> unstable · <n> not measured
Regressions vs base: <n> beyond noise | none | no base
Not measured: <load test: not approved at /blueprint | LCP: no tool | …> | nothing
Unverified (dropped, citation did not resolve): <n>

| ID | Severity | Title | Where | Kind | Evidence | Status |
|---|---|---|---|---|---|---|
| PA-1 | Critical | p95 GET /orders over budget | src/orders/list.ts:40 | threshold | 260 ms vs < 200 ms (perf/p95-orders.txt) | open |
| PA-2 | Critical | Export loads all rows into memory | src/export/csv.ts:18 | unbounded | 10k → 100k rows: 0.4 s → 4.9 s, 80 → 790 MB (perf/PA-2.txt) | open |
| PA-3 | Medium | Re-render of every row on filter change | src/ui/Table.tsx:72 | static | potential impact | open |

## Findings

### PA-1 · Critical · <title>
- Where: `file:line` · Kind: threshold · pre-existing: no
- Evidence: Lab (<tool>) `<command>` → median <x> (min–max <a>–<b>, n=<5>) · perf/<file>.txt | potential impact: <mechanism, how cost grows>
- Base: median <x> (min–max …) → feature <y>; noise <z>: regression | within noise | no base: new surface
- Fix: <the specific change> (pattern: optimization-patterns.md#<section>) · design change: no
- Measure fix with: <metric> · `<command>` (<n> runs, 1 warm-up) · baseline <x> at <sha> · target <number>
- Status: open | picked → TASKS P<n> | accepted risk: "<owner's words>" <date> | fixed at <sha> (<metric> <before> → <after>, perf/<file>.txt)

## Thresholds (SPEC §23)
| Metric | Number | Feature (median, min–max, n) | Base | Delta vs noise | Verdict | Command | Output | Guard |
|---|---|---|---|---|---|---|---|---|
| p95 GET /orders | < 200 ms | 260 ms (240–275, 5) | 150 ms (142–160, 5) | +110 ms > 35 ms | fail · PA-1 | `k6 run load/orders.js` | perf/p95-orders.txt | missing · PA-4 |
| JS bundle, main | < 200 KB gzip | 184 KB (1) | 181 KB | +3 KB | pass | `npm run size` | perf/size.txt | CI `size-limit` (.github/workflows/ci.yml:41) |
Not measured:
- <metric> — <why: no command | no tool | needs an environment we may not use | load test not approved>

## Query plans
| Query | Where | Tip: scan, est/actual rows, time | Base | Output |
|---|---|---|---|---|
| orders by customer, newest first | src/orders/repo.ts:22 | Seq Scan orders, 1/48k rows, 38 ms | — (new) | perf/plan-orders.txt |
<or: N/A: no local or test database | no queries in scope>

## Static pass
| Section | Group | Verdict | Evidence |
|---|---|---|---|
| Backend | 1 Unbounded work | PA-2 | src/export/csv.ts:18 |
| Backend | 2 N+1 | ok | include at src/orders/repo.ts:30 |
| Frontend | — | N/A | UI not touched |

## Guards
| Metric | Guard | Verdict |
|---|---|---|
| p95 GET /orders | — | missing · PA-4 |
| JS bundle, main | `size-limit` in CI (.github/workflows/ci.yml:41) | guarded |

## Field data (owner-supplied)
<source, metric, p75, window; what it says about the scope> | none supplied

## Tools
| Need | Tool and command | Result |
|---|---|---|
| Load | `k6` (present) | ran |
| Lab CWV | — | not measured: no Lighthouse, no browser MCP |

## Changes since previous audit
(rerun only)
- Code changed since <sha>: <diffstat line>
- Picked last time: PA-1 → fixed at <sha> (p95 260 → 140 ms) · PA-3 → still open · PA-5 → gone with the code

## Attempts
Carried over unchanged on every rerun. /build (or /fix in a bug folder) appends a row per attempt of a perf package, kept or reverted; read it before proposing a fix: a reverted idea is not tried again.
| Date | PA | Idea | Before → after (command, n) | Verdict | Why |
|---|---|---|---|---|---|
| 2026-12-20 | PA-1 | include customer in the orders query | p95 260 → 140 ms (`k6 run load/orders.js`, 5) | kept <sha> | 48 queries → 1 per request |
| 2026-12-20 | PA-1 | cache the customer lookup | p95 140 → 138 ms (same, 5) | reverted | within noise (±12 ms) |

## Owner's decision
<written after the answer>
Fix: PA-1, PA-2 → TASKS.md P<n> — next: /build | /fix, then /review-code (delta), then /perf
Owner does (outside the repo): <instance size, CDN setting>
Escalations: <PA-n → /blueprint | /diagnose>
Accepted risks: <PA-n, the owner's words>
```

## Package lines

Added to the TASKS package (tasks-queue.md) after `Scenarios:`, one `Perf:` line per finding and one `Keep/revert:` line for the package, filled from the finding's "Measure fix with". The package is alone in its wave, so nothing else runs while it measures. /build and /fix know nothing about PERF.md beyond these lines and follow them verbatim, so the `Keep/revert:` line carries the absolute path of the log, its row format and the "read it first" rule.

```markdown
- Perf: PA-1 · <metric> · baseline <median (min–max), n> at <sha> · target <number> · `<command>` (<n> runs after 1 warm-up, <data size>)
- Keep/revert: before the first change, run each command at the package start in the worktree: that median is the baseline. One change per attempt. Re-measure with the same command, data, build mode, machine and runs. Keep only if the median moves toward the target by more than the noise (the larger min–max spread of the two series) and every test stays green; commit it with "before → after" in the message. Within noise → revert. Worse → revert. A test went red → revert, even if the number improved. A reverted change is never committed. Every attempt, kept or reverted, goes to the Attempts table of <abs path>/PERF.md as `date | PA-n | idea | before → after (command, n) | verdict | why`; read that table first and skip an idea already reverted.
```

## Chat summary

```
PERF: <feature | path> at <sha> — .scratch/<folder>/PERF.md
Open: Critical <n> · High <n> · Medium <n> · Low <n>
Thresholds: <n> pass · <n> fail · <n> not measured · Regressions vs base: <n> | no base
Worst: <what is slow → what users notice> (<measured: before → now | potential impact>)
Not measured: <list> | nothing
```

Then the question: what to fix, what to accept as a risk, or nothing.
