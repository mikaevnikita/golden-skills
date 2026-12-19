---
name: tdd
description: 'Test-first discipline for any change in behaviour. Use when building a feature, fixing a bug, changing a rule, or asked for tests or red-green-refactor, even when tests are not mentioned and the change looks obvious. The rules: stated seams, red before green, expected values from an independent source. Not for changes with nothing independent to assert against (config, wiring, plain CRUD delegation, type annotations, docs, static content), behaviour-preserving refactors, or browser testing.'
---

# TDD

This is a rulebook, not a process. Whatever runs the work (the /build tester and coder, /fix, a small feature, a one-off change) runs the loop; these rules make the loop produce tests worth keeping. A brief that is more specific than this, such as a /build or /diagnose brief, wins for its own run.

Details: [references/tests.md](references/tests.md) (what a good test is), [references/mocking.md](references/mocking.md) (test doubles), [references/pyramid.md](references/pyramid.md) (levels, sizes, which kind of test).

## Before the first test

- **Commands.** Find how this repo tests: checked-in wrappers, scripts, CI workflows, `AGENTS.md`/`CLAUDE.md`, SPEC §16. Find the command for one focused test and the one for the full suite. Never assume a default like `npm test`.
- **Language.** Read `GLOSSARY.md` and the ADRs in the area. Test names and fixtures use the project's terms.
- **Seams.** SPEC §22 or a mini-spec's `Test seams:` line names them (approved at Gate 1 or the light Gate 1) → use those, do not ask again. None named → pick them yourself before writing any test: the highest seam that tests the behaviour, existing ones first, as few as possible. Record each one as `seam — catches … / doesn't catch …` (in the SPEC if there is one, else in your report) and go on; the owner sees it at the next gate. No test goes at a seam you have not written down.
- **Is a test possible?** A test needs an expected value from an **independent source of truth**: a literal from the spec, a worked example, a recorded response, a known-good output. Wiring, config, plain CRUD delegation, type annotations, docs and static content have none: a test there restates the code (a tautology). Write no test. Check the change with typecheck, build or a smoke run, and say so in one line: `No test: <change> — <why nothing independent to assert against>; checked by <command>`.

## The loop: red → green

1. **Red.** Write one test at a recorded seam, through the public interface. Run it and **show the output**. It must fail **for the right reason**: an assertion that carries the missing behaviour, or the NotImplemented from a stub. A compile, import, syntax or fixture error is the wrong red: fix the test first.
2. **Green.** Write the least code that passes it: no options, branches or abstractions that no test asks for yet. Run the focused test, then the tests near the change.
3. **Next.** The next test. The first one is a **tracer bullet** through the whole path; each later one responds to what the last cycle showed.

Before calling the work done, run the full suite with the repo's own command: 0 skipped, 0 focused.

- **Vertical slices.** One test, then its code, then the next. Writing all the tests and then all the code (horizontal slicing) tests imagined behaviour. **The one exception**: a batch of tests is fine against **approved interfaces** and **S-n scenarios with expected literals** from the SPEC, which is how the /build tester works. The spec, not the imagination, fixes the behaviour there.
- **No refactor step.** Green means stop. Cleanup belongs to /review-code (Standards lens) and /tidy; note what you saw instead of fixing it on the way.
- **Bug → red test first** (Prove-It): a test that reproduces the user's symptom goes red before any fix, then green after it. The full process, including what to do when no correct seam exists, is /diagnose.
- **Browser and front-end** testing (DevTools, Playwright, component tests, browser E2E): use the browser-testing skill if the frontend module is installed; otherwise use the project's existing browser or component test setup with the same rules (red first, a seam written down, expected values from the spec), and drive a real browser only through it.

## A good test, in short

Hard to fool: ask **what could look right and still be wrong?** and pick the test kind that answers it. Behaviour through the interface, doubles only at system edges, property / differential / E2E: [references/tests.md](references/tests.md), [references/mocking.md](references/mocking.md).

## Rationalizations

| Thought | Reality |
|---|---|
| "I'll write the test after the code works" | A test written after tests the implementation you wrote, and is never seen red. |
| "Too simple to test" | If it has an independent expected value, the test costs a minute. If it has none, say why and skip it; that is the rule, not a shortcut. |
| "I checked it by hand" | A manual check does not run tomorrow. |
| "It passed first time, great" | It proves nothing: the behaviour already exists, or the test cannot fail. |
| "Let me rerun the tests to be sure" | Unchanged code gives the same result. Rerun after a change. |
| "While it's green I'll tidy up" | Cleanup is /review-code and /tidy. Green means stop. |
| "I'll mock this module to keep it simple" | Mocking your own code hides the integration bugs the test exists to catch. |

## Red flags

- "All tests pass" with 0 tests run.
- A snapshot nobody reviewed.
