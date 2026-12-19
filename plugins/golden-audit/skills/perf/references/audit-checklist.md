# Audit checklist

What the auditor walks, for the sections the orchestrator enabled. Every numbered group ends with a verdict: **ok** (what you read, `file:line`), **PA-n**, or **N/A** with the reason. A finding from reading is `potential impact`, with its mechanism (how cost grows with N, calls per request, bytes per load); it becomes measured only with a command and its output. Recommend only the detected stack's own idioms.

## Sections

| Section | On when | Off |
|---|---|---|
| Backend | the scope has request handlers, jobs, queries, queues or stores | one line: `N/A: no server code in scope` |
| Frontend / CWV | the diff touches UI: components, pages, templates, styles, client assets, client dependencies | `N/A: UI not touched` (a path audit: no UI in the path) |
| CLI | the scope is a command-line entry point | `N/A` |
| Library | the scope is a package other code imports | `N/A` |

Guards (§G) and growth (§7 of measurement.md) apply whatever the sections.

## Backend

1. **Unbounded work**: list queries and endpoints with a limit and a stable order; no whole-table, whole-file or whole-collection read into memory; no export or batch job that loads everything before writing; loops bounded by input the caller controls. On data that grows, a miss here is Critical.
2. **N+1**: no query or remote call inside a loop over results; relations fetched in the same query or in one batch call.
3. **Query shape and indexes**: new filters and sorts have an index matching the shape (equality columns first, then range or sort); the plan confirms it (measurement.md §6); a new index on a write-heavy table weighs its write cost; no function on an indexed column, no leading wildcard on a B-tree.
4. **Request path**: no heavy synchronous work (crypto, parsing, image work, big JSON) in a handler; independent awaits run in parallel; repeated computation hoisted; payloads sized to what the caller uses.
5. **Connections and outbound calls**: one pool per process, `instances × max` under the database's limit; timeouts on every outbound call; clients and handles released on every path, error paths included.
6. **Caching** (only where the scope adds or changes one): the cached call was expensive; the key includes every input the result varies on (tenant, viewer, locale, permissions, flags); one invalidation strategy and a stated staleness window; bounded size; stampede protection on hot keys; nothing cached whose staleness is a correctness bug.
7. **Memory**: no growing module-level maps, listeners or caches without eviction; streams for large bodies and files.
8. **Load profile** (when §22 approved a load test): the run's p95 and error rate against §23; saturation point if the profile ramps.

## Frontend / CWV

1. **Bundle**: size per entry from the build output against §23 (default 200 KB gzip); new dependencies' cost; route-level and heavy-feature code splitting; nothing blocking in `<head>`.
2. **LCP**: the LCP element identified; its image not lazy, prioritized, sized and in a modern format; no render-blocking CSS or fonts in its way; server response for the document not the bottleneck.
3. **CLS**: width and height (or aspect ratio) on images, video, iframes and embeds; space reserved for late content and ads; font swap metrics adjusted where a custom font is new.
4. **INP**: no long tasks (> 50 ms) in event handlers; non-urgent work deferred out of the handler; long loops yield; no layout read-then-write in a loop.
5. **Rendering**: re-renders scoped (state where it is used, narrow effect and watcher dependencies, memoization only where a profile shows cost); long lists virtualized.
6. **Network**: no duplicated or waterfall requests that could be parallel or one bulk call; no over-fetching; static assets with content hashes and long cache lifetimes.
7. **Third parties**: new scripts async or deferred, heavy widgets behind a facade.

## CLI

1. **Startup**: no heavy imports or work before argument parsing; `--help` and `--version` fast.
2. **Throughput**: input streamed, not read whole; output buffered; work per item does not grow with the total.
3. **Memory**: peak memory on the large fixture bounded by the input chunk, not the input.
4. **External processes and I/O**: no process spawned per item where one would do; files opened once.

## Library

1. **Complexity of the public API**: the documented cost holds; no hidden O(n²) on inputs callers control.
2. **Allocations on hot paths**: no per-call allocation that a caller in a loop pays; reuse where the API allows.
3. **Import cost**: tree-shakeable entry points, `sideEffects` declared, no heavy dependency pulled by a light import; size-limit row if the project has one.
4. **Benchmarks**: the changed functions are covered by the project's bench suite, run on base and feature.

## G. Guards

For every performance row of SPEC §23 (path mode: every budget the project configures): is there a check that fails when the number regresses? Look for a test asserting it, a CI step running the command with the threshold (size-limit, Lighthouse CI budgets, a k6 threshold, a bench comparison), and whether CI actually runs it (the workflow file, not only a script in `package.json`). Verdict per metric: `guarded: <file:line or CI job>` | `missing` → a finding (Medium; High when the metric already failed or regressed in this audit). /perf reports the gap; it never writes the guard.
