# Pyramid, sizes, which test

A guide for where testing effort goes. When SPEC §22 already fixes the seams and levels, follow it; this is the reasoning behind it.

## The pyramid

```
        /\        large   ~5%   whole system, key scenarios only
       /--\       medium  ~15%  real local dependencies, API and DB boundaries
      /----\      small   ~80%  in-process logic, milliseconds each
```

Most tests are small: fast, deterministic, easy to diagnose. Fewer at each level up. Test a behaviour at the **fastest seam that can show it**; move up a level only for what the lower one cannot catch (the wiring, the real database's semantics, the flow across services).

If you care about a behaviour, it has a test. Infrastructure changes, migrations and refactors are not responsible for catching your bugs; your tests are.

## Sizes, by resources

| Size | Allowed | Speed | Typical |
|---|---|---|---|
| **Small** | one process; no I/O, network or database | milliseconds | pure functions, transforms, domain rules |
| **Medium** | several processes, localhost only, no external services | seconds | API handler with a test database, a repository against a real local DB |
| **Large** | several machines, external services | minutes | end-to-end flows, staging integration, load tests |

Size is about what a test touches, not what it is called. A "unit" test that opens a socket is medium.

## Which test

```
Pure logic, no side effects?               → small
Crosses a boundary (API, DB, files)?       → medium, against the real local dependency or a fake
A critical flow that must work end to end? → large, one per key scenario
An invariant?                              → property test, usually small
Replacing existing behaviour?              → differential test against recorded old outputs
```

Large tests are slow enough that red → green stops paying for itself. Write them after the behaviour already works at a faster seam, and keep them to the critical paths. Browser-driven tests (Playwright, DevTools, component tests): use the browser-testing skill if the frontend module is installed; otherwise the project's existing E2E or component test tool, kept to the critical paths.

## Seams and cost

When proposing a seam, the three questions are the pyramid in miniature:

- **Catches**: which wrong behaviours a test here would see (logic, wiring, the database's real semantics, serialisation, the contract).
- **Misses**: what lies outside it (the layer above, the real third party, concurrency).
- **Cost**: run time, setup (a database, a fixture server), flakiness risk.

Example: `checkout service with in-memory repository — catches pricing and coupon rules / misses SQL and the HTTP contract / ms, no setup` versus `POST /checkout against a test DB — catches rules, wiring, SQL, the contract / misses the real payment provider / ~1 s per test, needs a DB container`.
