# Looking in the browser

Workflows for whatever browser tool you have (see "Which browser" in SKILL.md). Tool names differ; the evidence is the same: screenshot, DOM, computed styles, console, network, performance trace, read-only script evaluation.

## A UI bug

```
1. REPRODUCE  open the page, trigger the bug, screenshot
2. INSPECT    console errors? the element's DOM and computed styles? the requests the UI made?
3. DIAGNOSE   actual vs expected: is it markup, CSS, JS or data?
              is the right data reaching the component? (network response vs what renders)
4. LOOP       a component test, Playwright test or probe script that goes red on the symptom
5. FIX        in source, not in the browser
6. VERIFY     reload, screenshot (compare with 1), console clean, the loop green
```

Under /diagnose, steps 4–6 belong to its process: it proves the cause and stops at the fix gate; /fix makes the red test green.

After a viewport or font change, measure layout only once fonts and resize observers have settled.

## A network problem

```
1. CAPTURE    open the network view, trigger the action
2. ANALYZE    URL, method, headers, payload vs the contract (SPEC §18), status, response body, timing
3. DIAGNOSE
   4xx       → the client sends the wrong data or URL
   5xx       → server error: read the server log
   CORS      → origin headers and the server's cross-origin config
   timeout   → server response time, payload size
   no request→ the code never sends it: event wiring, a guard, an early return
   two requests → double submit, effect running twice, missing dedupe
4. VERIFY     replay the action, confirm one request with the expected response
```

## Slowness

```
1. BASELINE   record a trace of the current behaviour (same page, same data, same viewport)
2. IDENTIFY   LCP, CLS, INP; long tasks (> 50 ms); re-renders that change nothing; waterfalls of requests
3. FIX        the specific bottleneck the trace shows
4. MEASURE    a second trace under the same conditions; compare numbers, not impressions
```

A single trace is noisy: repeat when the difference is small. Thresholds from SPEC §23 and before/after audits are /perf; a slowdown reported as a bug goes to /diagnose's performance branch.

## Console triage

```
ERROR
  uncaught exception          → a bug in the code
  failed request              → API, URL or CORS
  framework warning as error  → component misuse (keys, hooks order, hydration mismatch)
  CSP / mixed content         → security configuration
WARN
  deprecation                 → breaks on the next upgrade
  framework warning           → a bug waiting (missing key, state update after unmount)
  performance hint            → a candidate bottleneck
LOG
  debug output                → state and flow; remove before done
```

The standard on the pages a change touches is **zero** errors and warnings. A message that was already there on the base branch is still reported, as pre-existing.

## Screenshots

Before the change, after the change, same page, same data, same viewport. Worth it for CSS and layout, responsive widths, loading and transition states, empty and error states. A screenshot shows that something renders; the assertion that it renders the right thing is a test.

## A test plan for a complex UI bug

For a bug with several steps or timing, write the plan before driving the browser, then follow it literally. Each step has an action, the expected result, and the console and network checks:

```markdown
## Test plan: completing a task animates and persists

### Setup
1. Open http://localhost:3000/tasks with the seeded fixture (3 active tasks)

### Steps
1. Click the checkbox on the first task
   - Expected: strikethrough, the task moves to "Completed"
   - Console: no errors
   - Network: one PATCH /api/tasks/:id with { "status": "completed" }
2. Click "Undo" within 3 s
   - Expected: the task returns to the active list
   - Network: one PATCH with { "status": "pending" }
3. Toggle the same task 5 times quickly
   - Expected: final state matches the last click; the task appears exactly once in the DOM
   - Network: no duplicate or out-of-order requests

### Result
- step: expected / got / ✓ or ✗, with screenshot paths
```

The plan's steps often become the E2E test for the scenario once the behaviour works.
