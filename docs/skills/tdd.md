# `tdd`

> Package: `golden`  ·  Invocation: discipline (agent loads it)

A rulebook for test-first work, not a process. Whatever runs the work (the /build tester and coder, /fix, a small feature, a one-off change) runs the red → green loop; this skill makes that loop produce tests worth keeping. It targets the model's habits of faking tests, writing tests after the code, and testing imagined behaviour. A more specific brief wins for its own run.

## When to use

The agent loads it by its description when:

- building a feature, changing a rule or fixing a bug;
- asked for tests or for red-green-refactor;
- a change in behaviour looks obvious and tests were not mentioned.

**Not for:** changes with nothing independent to assert against (config, wiring, plain CRUD delegation, type annotations, docs, static content), which get a one-line "No test" note instead. Behaviour-preserving refactors. Browser and front-end testing (`browser-testing` if the frontend module is installed, otherwise the project's existing setup under the same rules).

## How it works

1. **Before the first test.** The agent finds the repo's own commands for one focused test and for the full suite (never a default like `npm test`) and reads `GLOSSARY.md` and the ADRs.
2. **Seams.** Seams approved at Gate 1 or the light Gate 1 (SPEC §22, or a mini-spec's `Test seams:` line) are used without asking again. If none are named, the agent picks the highest seam that tests the behaviour and records it as `seam — catches … / doesn't catch …`; the owner sees it at the next gate.
3. **Is a test possible?** A test needs an expected value from an independent source: a literal from the spec, a worked example, a recorded response, a known-good output. Without one a test restates the code. The agent writes none and says so in one line: `No test: <change> — <why>; checked by <command>`.
4. **Red.** One test at a recorded seam, through the public interface, run with its output shown. It must fail for the right reason, not with a compile, import or fixture error.
5. **Green.** The least code that passes. The first test is a tracer bullet through the whole path; each later one responds to what the last cycle showed.
6. **Done.** The full suite with the repo's command: 0 skipped, 0 focused.

Rules alongside the loop:

- **Vertical slices.** One test, then its code. The one exception: a batch of tests against approved interfaces and spec scenarios with expected literals, which is how the /build tester works.
- **No refactor step.** Green means stop. Cleanup goes to /review-code and /tidy.
- **Hard to fool.** Ask "what could look right and still be wrong?"; test doubles only at system edges.

## Inputs and outputs

| Reads | Writes |
|---|---|
| Repo test commands (`CLAUDE.md`/`AGENTS.md`, scripts, CI, SPEC §16) | Test files, written before the code |
| `GLOSSARY.md`, ADRs | Seam records (`catches / doesn't catch`) in the SPEC or the report |
| SPEC §22 or the mini-spec `Test seams:` line | `No test:` lines where no independent expected value exists |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `tdd` | A reference rather than a loop driver; tests only at agreed seams with "catches / misses" notes; reading the glossary and ADRs first; anti-patterns (implementation-coupled, tautological, mock drift, horizontal slicing); mocks only at system boundaries; vertical slices and tracer bullets; no refactor step in the loop |
| Addy Osmani | `test-driven-development` | Discover the stack and the repo's commands first; Prove-It for bugs; rationalizations and red flags (including rerunning unchanged code); DAMP, AAA, state over interactions, flaky tests; the doubles order real > fake > stub > mock; the test pyramid and S/M/L sizes; the broad trigger in the description |

**Changed or left out:**
- No refactor step (Osmani has one): agents skip it, and cleanup lives in /review-code and /tidy.
- No test without an independent expected value, stated as a rule for when to write none.
- Seams approved at a gate are reused; unnamed seams are recorded and the work goes on, instead of confirming each one with the owner first (Pocock asks).
- Browser, DevTools and JS/TS-specific patterns moved out to `browser-testing`.

## See also

- /build — runs the loop with a separate tester and coder on the medium path.
- /fix — runs the loop on a bug's frozen red test.
- /diagnose — the full bug process behind Prove-It.
- `codebase-design` — the seams and interfaces tests cross.
- /review-code, /tidy — where cleanup goes instead of a refactor step.
