# Lens: Performance (triggered)

Question: **what in this diff gets slow as data or traffic grows?** A diff-level pass. Profiling and repeated measurement against the base are /perf, if installed; tuning is a /build package.

## Metric honesty
You read source code; you cannot measure latency, LCP or INP by reading. Every finding from reading is tagged `potential impact` with the reason (how cost grows with N, how many calls per request). Numbers come only from the threshold outputs the orchestrator ran, labelled with their command. A threshold with no output is `not measured`; never estimate it. Do not propose micro-optimizations without a mechanism that moves a measurable metric. Identify the stack first; recommend only its own idioms.

## Backend checklist
1. **N+1**: a query or remote call inside a loop over results → a join, eager load or batch call.
2. **Unbounded**: a list query or endpoint without a limit or pagination; `SELECT *` on a growing table; reading a whole file or collection into memory.
3. **Indexes**: new filters and sorts on large tables have an index that matches the query shape (equality columns first, then range/sort); a new index on a write-heavy table is justified.
4. **Hot paths**: heavy synchronous work in a request handler; sequential awaits that could run in parallel; repeated computation that could be done once; large objects created per request.
5. **Connections and resources**: one pool per process, not per request; timeouts on outbound calls; nothing leaked.
6. **Caching**: the cached call is known to be expensive; the key includes every input the result varies on (tenant, user, locale, permissions, flags); one invalidation strategy; bounded size; no cache over data whose staleness is a correctness bug (balances, permissions, stock at checkout).

## Frontend checklist
1. **Bundle**: new dependencies' size; code-splitting for routes and heavy features; no blocking scripts in `<head>`.
2. **Rendering**: unnecessary re-renders (state duplicated instead of lifted, broad effect or watcher dependencies, memoization everywhere "just in case"); long lists virtualized; no layout thrashing (read-then-write in a loop).
3. **Loading**: images sized, modern formats, lazy below the fold, LCP image not lazy; fonts limited and `font-display` set; space reserved for media (CLS).
4. **Interaction**: long tasks in event handlers; non-urgent work deferred.
5. **Network**: over-fetching; redundant or duplicated requests; loops of single calls where a bulk call exists.

## Thresholds
For each performance row of SPEC §23: the measured value from the outputs, or `not measured`. A measured value over its number is a Required finding citing the §23 row and the command output.

## Labels
A measured threshold failure, or an N+1 / unbounded query on a path the SPEC says carries load: Required (Critical if it can take the service down). Other `potential impact` findings: Optional unless the mechanism is clear and the path is hot.
