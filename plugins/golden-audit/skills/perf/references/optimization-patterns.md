# Optimization patterns

One concrete fix per common finding, for the `Fix:` line of a finding and for whoever builds it. Open the section the finding needs; this file is not read top to bottom. Examples are TypeScript, SQL and HTML; the rule carries to any stack, the code is one way to meet it. A pattern is a hypothesis until keep/revert says otherwise.

## N+1 queries

```typescript
// BAD: one query per task
const tasks = await db.tasks.findMany();
for (const t of tasks) t.owner = await db.users.findUnique({ where: { id: t.ownerId } });
// GOOD: one query with the relation
const tasks = await db.tasks.findMany({ include: { owner: true } });
// or one batch: SELECT … FROM users WHERE id = ANY($1)
```

The guard: a test that counts queries for a page of N rows and asserts a constant.

## Unbounded reads

```typescript
// BAD
const all = await db.tasks.findMany();
// GOOD: limit and a stable order; keyset pagination for deep pages
const page = await db.tasks.findMany({
  where: cursor ? { id: { lt: cursor } } : {}, orderBy: { id: 'desc' }, take: 50,
});
```

Exports and batch jobs stream or page through the set (a cursor, `COPY … TO STDOUT`, chunks of N) and write as they go. Adding a limit to an existing endpoint changes its contract: that is /blueprint's.

## Queries that ignore their index

Read the plan before and after (measurement.md §6):

| In the plan | Meaning | Fix |
|---|---|---|
| `Seq Scan` on a large table where an index was expected | no usable index for this predicate | index the query's shape |
| estimated `rows=` off by 10× or more | stale statistics | `ANALYZE`, then re-read the plan |
| `Sort` above the scan | the index covers the filter, not the `ORDER BY` | composite index with the sort column last |

```sql
CREATE INDEX idx_tasks_owner_created ON tasks (owner_id, created_at DESC);
```

An index will not help: the dominant value of a low-selectivity column (a partial index serves the rare value), a leading wildcard (trigram or full-text), a function on the column (index the expression: `lower(email)`). Every index taxes every write. An index that did not change the plan is a revert.

## Connection pool exhaustion

Signature: every endpoint slows at once, time is spent waiting for a connection, the database shows idle sessions.

```typescript
const pool = new Pool({ max: 10, idleTimeoutMillis: 30_000, connectionTimeoutMillis: 5_000 });
// one per process; instances × max < max_connections; fail fast instead of queueing
```

Find what holds connections (long transactions, a missing release on an error path) before resizing. Unbounded instance counts (serverless, autoscaling): a multiplexing proxy (pgbouncer, RDS Proxy), not a bigger `max`.

## Caching

Cache what is expensive and read far more often than it changes; caching a fast call adds a hop and a staleness bug.

| Layer | Use when | Cost |
|---|---|---|
| In-process (LRU) | small, hot, per-instance staleness acceptable | instances drift; invalidation reaches one |
| Shared (Redis, Memcached) | instances must agree, recompute is expensive | a network hop and a service to run |
| CDN / edge | public responses identical per URL | a bad response is hard to recall |

- Key on every input the result varies on: tenant, viewer, locale, permissions, flags.
- One invalidation strategy: TTL (state the staleness window), event or tag, or versioned keys.
- Stampede: coalesce concurrent misses behind one in-flight promise, or serve stale while one request recomputes.
- Negative results with a shorter TTL; origin errors never cached; eviction and a memory ceiling set.
- Never cached: balances, permissions, stock at checkout, per-user data under a key without the user.

```typescript
const inFlight = new Map<string, Promise<unknown>>();
function loadOnce<T>(key: string, fetcher: () => Promise<T>): Promise<T> {
  const hit = inFlight.get(key) as Promise<T> | undefined;
  if (hit) return hit;
  const p = fetcher().finally(() => inFlight.delete(key));
  inFlight.set(key, p);
  return p;
}
```

## Request path

- Independent awaits in parallel: `await Promise.all([a(), b()])`.
- CPU-heavy work (image, PDF, large parse, crypto at volume) off the request: a worker thread or a queue job.
- Bulk calls instead of loops of single calls; response compression; payload trimmed to the fields the caller uses.

## Streaming (CLI, exports, large files)

```typescript
// BAD: whole file in memory
const rows = (await readFile(path, 'utf8')).split('\n');
// GOOD: line by line
for await (const line of createInterface({ input: createReadStream(path) })) handle(line);
```

## Images (LCP, CLS)

```html
<img src="/hero.avif" width="1200" height="600" fetchpriority="high" alt="…">        <!-- LCP: never lazy -->
<img src="/card.webp" width="400" height="300" loading="lazy" decoding="async" alt="…"> <!-- below the fold -->
```

`srcset`/`sizes` for resolution switching; `<picture>` with AVIF and WebP sources when art direction or format fallback is needed; every image, video and embed with dimensions or an aspect ratio.

## Bundle

Route-level splitting and lazy heavy features give the real gains; modern bundlers already tree-shake ESM named imports, so profile before changing import style.

```typescript
const Settings = lazy(() => import('./pages/Settings'));
```

Check a new dependency's gzip cost and whether a lighter one or the platform already does the job.

## Re-renders and long tasks

- A new object or function created in render is a new prop every time: hoist constants; memoize only what the profile shows is expensive.
- Long lists: virtualize.
- Long loops in handlers: chunk the work and yield to the main thread between chunks (`scheduler.yield()` where supported, else `setTimeout(0)`); move non-urgent work (analytics, logging) out of the handler.
- Batch DOM reads, then writes; animate `transform` and `opacity`.

## Fonts

Few families and weights, WOFF2, self-hosted, the LCP font preloaded, `font-display: swap` (or `optional`), subset with `unicode-range`, fallback metrics adjusted (`size-adjust`) to cut swap shift.

## Newer platform APIs (optional)

Useful where the stack and the browsers allow; their absence is never a finding.
- **Speculation Rules**: prefetch or prerender likely next navigations.
- **View Transitions**: animated route changes without layout jumps.
- **Long Animation Frames (LoAF)**: attribute slow interactions in field data.
- **`scheduler.yield()` / `scheduler.postTask()`**: prioritized yielding for INP.
- **`content-visibility: auto`** with `contain-intrinsic-size`: skip rendering of off-screen sections.
- **bfcache**: no `unload` handlers, no `Cache-Control: no-store` on HTML, so back and forward are instant.
