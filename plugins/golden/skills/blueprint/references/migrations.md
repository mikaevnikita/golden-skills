# Migrations, replacement and removal

Read before writing §18 and the slicing whenever the feature changes a schema, moves data, replaces a component or removes old code. Data is the one thing a revert does not bring back, so every irreversible step is shown to the owner in its own Gate 1 block and is an escalation in /build if it was not.

## Schema: expand → migrate → contract

During a rollout old and new code run at the same time, so the schema must be valid for both at every step. Never change a column in place.

1. **Expand**: add the new shape beside the old (nullable column, new table, new index). Old code ignores it.
2. **Dual-write**: the app writes both old and new.
3. **Backfill** existing rows in batches, throttled, off the hot path. One `UPDATE` over millions of rows locks the table.
4. **Switch reads** to the new shape; keep writing both; let it bake.
5. **Contract**: stop writing the old shape, then drop it in a separate, later step, once no code reads it.

Example, renaming `name` to `full_name`: add `full_name` nullable → write both → backfill → read `full_name` → stop writing `name` → drop `name` later.

Rules for the plan:
- Additive first; destructive (drop, rename, type narrowing) last and on its own, in its own package.
- Every migration has a **down path that has been run**, or is marked irreversible with what is lost.
- A schema change and the code depending on it are never in the same package.
- Build large indexes without blocking writes (e.g. `CREATE INDEX CONCURRENTLY` in Postgres).
- A risky cutover goes behind a feature flag (§25).

## Replacing a component

- **Strangler**: run old and new side by side and route traffic over in steps (0% → canary → 50% → 100% → remove the old). Each step is a package or a rollout stage.
- **Adapter**: keep the old interface for callers, delegate to the new implementation, migrate callers one at a time.
- **Flagged switch**: a flag chooses old or new per caller or user; the flag has an owner and a removal date.
- Hyrum's law: callers depend on every observable behaviour, bugs and timing included. Characterize the old behaviour first (§15) and decide explicitly which quirks the new one keeps.

## Removing old code

Plan removal as its own slice, after the replacement is proven:
1. Confirm zero use (call sites, logs, metrics, dependency analysis), not "probably unused".
2. Remove the code together with its tests, config, docs and flags.
3. Remove the deprecation notices.
If you own what is removed, you migrate its callers; announcing a deprecation and leaving callers to cope is not a plan.
