# Lens: Correctness

Question: **does the code do what it claims, on every path?** Hunt bugs in the diff: the cases the author did not think about. Not style, not spec coverage (other lenses).

## Checklist
For each changed function and each path into it:
1. **Inputs at the edges**: null/undefined/None, empty string or collection, zero, negative, maximum, very large, duplicates, unicode, wrong type at a system edge.
2. **Boundaries**: off-by-one in loops, ranges, slices, pagination, dates and time zones, inclusive vs exclusive limits.
3. **Error paths**: every call that can fail is handled; errors are not swallowed or turned into a silent default; the error returned is the one the contract names; partial failure leaves no half-written state (transaction, rollback, compensation).
4. **State**: invalid state reachable (flag combinations, a status skipped); stale state after an update; mutation of shared or input data; caches not invalidated.
5. **Concurrency**: races on read-modify-write, double submit, retries without idempotency, out-of-order responses, missing `await`, unhandled promise rejections, locks never released, resource leaks (connections, files, listeners, timers).
6. **Arithmetic and types**: integer overflow, float money, rounding, precision, implicit conversions, unchecked casts.
7. **Integration**: callers of a changed function still get what they expect (return shape, nullability, thrown errors, ordering); the changed code handles what its callers actually pass.
8. **Time and environment**: clock, locale, time zone, file system, network assumed in a way production will not honour.
9. **Invariants** (SPEC §19): no path breaks one.

## Before reporting
Prove it to yourself. Read the callers, the guards upstream and the tests that reach the code: a null that a validator upstream already rejects is not a finding. State the concrete input or sequence that triggers the bug and what happens. A probe you need to run goes in your own worktree. A suspected bug you cannot pin to an input is `judgement call`.

## Labels
Wrong result, data loss or corruption, crash on a reachable input: Critical. A reachable unhandled error path, a race with a plausible trigger, a leak: Required. A defensive gap with no reachable trigger today: Optional.
