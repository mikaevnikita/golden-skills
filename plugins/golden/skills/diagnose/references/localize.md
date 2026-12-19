# Localize: where to look

Decision trees for narrowing the search, stack-agnostic. Each branch is a source of hypotheses, not a verdict: whatever a branch suggests still goes through a prediction and a probe.

## Which layer is failing?

```
├── UI            → console, rendered state, network requests the UI made
├── API / backend → server logs, the request and response at the boundary
├── Database      → the query actually sent, the schema, the data itself (integrity, nulls, duplicates)
├── Build tooling → config, dependency versions, environment the build ran in
├── External service → connectivity, its API changes, rate limits, its error bodies
└── The test itself → is the test right? (a false red is a bug too, in the test)
```

Probe at the boundary between two layers first: the value going in and the value coming out tell you which side to search.

## Cannot reproduce on demand

```
├── Timing-dependent?
│   ├── timestamps at the boundaries around the suspected area (tagged)
│   ├── artificial delays to widen a race window (tagged experimental edit)
│   └── load or concurrency to raise the collision rate
├── Environment-dependent?
│   ├── runtime and OS versions, environment variables, locale, time zone, clock
│   ├── data differences: empty vs populated store, one specific record
│   └── a clean environment (CI, a fresh container) vs the local one
├── State-dependent?
│   ├── state leaking between tests or requests
│   ├── globals, singletons, shared caches, connection pools
│   └── the scenario alone vs after other operations (order dependence)
└── Still random?
    └── stop and ask the owner (loop.md, "When no loop can be built"):
        environment access, a masked artefact, or temporary instrumentation through a normal change
```

"Document it and wait for it to recur" is not an ending here; the ask to the owner is.

## Triage by kind of failure

**A test fails after a change**
```
├── the change touches code the test covers → is the test right, or the code?
│   (a test that looks outdated is evidence to show the owner, never a reason to edit it)
├── the change touches unrelated code → a side effect: shared state, imports, globals, registration order
└── the test was already flaky → timing, order dependence, an external dependency; raise the rate (loop.md)
```

**The build fails**
```
├── type error       → read the error at the cited location, then the types flowing into it
├── import / module  → the module exists, the export matches, the path resolves in this build mode
├── config           → syntax and schema of the build config; what changed in it
├── dependency       → the lockfile vs the manifest; what moved since the last green build
└── environment      → runtime and tool versions vs what the project pins
```

**A runtime error**
```
├── "undefined / null where a value was expected" → follow the value back to where it was produced
├── network / CORS   → URL, headers, the server's cross-origin config
├── blank screen / crashed render → error boundary, console, the component that threw first
└── wrong behaviour, no error     → compare the data at each boundary with what it should be
```

## Root cause, not symptom

Keep asking "why does this happen?" until the answer is code or data you can point at, not the place the bug shows.

```
Symptom: the user list shows duplicate entries
Symptom fix:  deduplicate in the list component
Root cause:   the query joins a one-to-many table and returns one row per match
Fix at:       the query or the data model
```

A cause that only explains *where* the bug shows is a symptom. Write the chain in DEBUG.md: `symptom ← … ← root`.
