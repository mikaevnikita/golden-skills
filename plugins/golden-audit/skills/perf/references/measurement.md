# Measurement: what to run and how to keep it honest

For the orchestrator's gather and for any measurement the auditor adds. Save each output under `<folder>/perf/<name>.txt`: the command on the first line, then the conditions line (§3), then the raw output of every run, warm-up included and marked.

## 1. Tools: only what is there

A tool is **present** when the project configures it (a script, a config file, a CI job, a dev dependency already installed) or its binary is already on the PATH (`command -v k6`). `npx`, `uvx`, `pipx run`, `go run pkg@version` and the like download on demand: that is installing. No tool → `not measured: no tool (<which would do it>)`.

| Section | Measures | Typical tools (if present) |
|---|---|---|
| Backend | latency p50/p95/p99, throughput, error rate under load | the project's load script, k6, autocannon, wrk, `hey`; a timing harness in the test suite |
| Frontend | lab LCP, CLS, TBT (lab stand-in for INP), bundle size per entry | Lighthouse (CLI or CI config), a browser/DevTools MCP if connected, the bundler's stats, `size-limit` / `bundlesize` config |
| CLI | wall time on a fixed input, peak memory | hyperfine, the project's bench target, `/usr/bin/time -v` (Linux) or `-l` (macOS) |
| Library | ops/s or ns/op of the public API, allocations, bundle cost of an import | the language's bench (`go test -bench`, `cargo bench`, criterion, pytest-benchmark, vitest bench, JMH), size-limit |
| Database | plan and actual time of a query | `psql` / `mysql` / the ORM's explain, against a local or test DB only |

Lab INP needs a real interaction trace (a DevTools MCP can record one). Lighthouse navigation mode gives TBT, not INP: label it TBT.

## 2. Where

- **Local**: the app started from the `CLAUDE.md` Commands block, else SPEC §16 "run locally", in production build mode (a dev server measures the dev server).
- **Test environment**: a disposable or test-only environment the project documents.
- **Staging**: only when the owner's invoking message says so; quote it in the page header.
- **Production**: never, not even a "light" read-only load, a Lighthouse run against the live URL, or a field-data fetch. Field data enters the page only when the owner attaches it.

## 3. Equal conditions

Base and feature are compared only when these match; write them in the conditions line of every output file:
- **Same machine and session**: one sitting, laptop on power, no other builds, tests or agents running. Note CPU model and the runtime version (`node -v`, `python -V`, …).
- **Same data**: the same fixture or seed at the same size. Use the size the SPEC says the feature must handle (§23 reason, §26), else a size large enough that the operation is not dominated by startup. Note row counts.
- **Same build**: production mode, same flags, same environment variables, same concurrency and duration for load.
- **Warm-up**: one run discarded on each side (JIT, caches, connection pools, disk cache). For a cold-start metric (CLI start, first load), say "cold" and clear the same caches before every run instead.
- **Runs**: the §23 row's count, else 5. Load tests: the §22 profile, at least 3 repetitions of the whole profile.
- **Interleave**: B F B F … when both can be up at once (different ports); otherwise alternate blocks of runs, never all base then all feature. Drift (thermal throttling, background jobs) then lands on both sides.
- **Browser**: same Lighthouse preset (mobile by default), same throttling, a fresh profile per run.

## 4. Numbers: median, spread, noise

Per series: **median** and **min–max** of the kept runs. Load tests report the tool's p95 per repetition; the series is those p95 values.
- **Noise** = the larger min–max spread of the two series (base, feature).
- **Delta** = feature median − base median. Beyond noise when |delta| > noise; otherwise `within noise`, and it is not a regression or a gain.
- A spread wider than about 20% of the median means the conditions are not equal: find why (background load, cold data) and rerun, or report the row as `unstable` with the spread, never as a pass.
- Threshold verdict: the feature median against the §23 number. A median under the number with max over it is `pass, unstable` and shown as such.

## 5. The base in a worktree

```
git worktree add <tmp>/perf-base <merge-base-sha>
```
Copy in the untracked fixtures SPEC §16 lists. Prepare it with the project's own frozen setup from §16 or `CLAUDE.md` (`npm ci`, `uv sync --frozen`, …): that installs the project's locked dependencies into the worktree and adds no tool. Build in production mode, run on a different port from the feature, measure, stop every process you started, then `git worktree remove <tmp>/perf-base`. The feature side runs from the tip; if that needs a build the owner's checkout does not have, use a second worktree at the tip the same way. Never `checkout`, `switch`, `stash` or `reset` in the owner's checkout.

## 6. Query plans

Only against a local or test database, never a shared one. Seed to the size in §3 and run `ANALYZE` first so the planner has statistics. `EXPLAIN ANALYZE` **executes** the statement: wrap any write in `BEGIN; EXPLAIN (ANALYZE, BUFFERS) …; ROLLBACK;`. Record per query: scan type per table, estimated vs actual rows, sort and hash nodes, buffers, execution time, and the same on the base when the query existed there. Other engines: MySQL `EXPLAIN ANALYZE` (8.0.18+), SQLite `EXPLAIN QUERY PLAN` (no timing), MongoDB `explain("executionStats")`. No local DB → `not measured: no local or test database`.

## 7. Growth check

"Unbounded" and "N+1" are shown by growth, not by a single timing: run the operation at N and 10N (rows, items, input size) under §3 conditions and report both medians, plus the query count when the ORM or the DB log can count it. Linear or worse growth on a path whose data grows is the measurement behind a Critical; a flat line drops the suspicion.

## 8. Lab and field

Every number carries its source: `Lab (<tool>, <preset>)`, `Trace (<DevTools MCP>)`, or `Field (<CrUX | RUM tool>, <p75>, <window>)`. Lab is one machine under fixed throttling; field is real users over weeks. They go in separate tables and are never averaged, compared row by row, or used to fill each other's gaps.
