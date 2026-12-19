# Lens: Tests

Question: **would these tests catch a regression?** Read the tests before the implementation: they show what the author thought the change does. Answer by experiment where you can, not only by reading.

## Checklist
1. **Present**: new or changed behaviour has tests; skipped, pending or focused (`.only`) tests are findings (the check outputs show skip counts).
2. **Behaviour, not implementation**: tests drive the public interface at a seam and assert what a caller can observe. A test that breaks under a refactor that keeps behaviour, or that asserts calls on internal collaborators, is coupled to the implementation.
3. **Real expectations**: expected values are literals (from SPEC §21 where they exist), not computed the way the code computes them. A tautology passes by construction.
4. **Fakes only at system edges** (database, network, clock, files, third parties); in-process code is called for real. A mock between internal functions hides integration bugs.
5. **Cases**: for each changed unit, happy path, empty input, boundaries, error paths, permissions, concurrency, where they apply. A missing case is a finding with the test to add.
6. **Browser tests** (if the diff has any): E2E only for scenarios §21 marks e2e, with the behaviour also covered at a faster seam; no fixed sleeps; elements found by role, label or text, not CSS structure; the app's own code not mocked.
7. **Invariants** (SPEC §19): each `I-n` touched by the diff has a test that would fail if it broke.
8. **Hygiene**: one concept per test; names read like a specification; tests independent (no shared mutable state, no order dependence); no sleeps for timing; snapshots only where every change is reviewed; no flakiness hints (random data without a seed, real time, network).
9. **Thresholds**: coverage and mutation numbers from the check outputs against §23. A gap is reported here.
10. **Bugfix**: the regression test asserts the user's symptom from DEBUG.md, at the right seam; the Prove-It results (red at the DEBUG.md sha, green at the tip, test unchanged) are in the check outputs.

## Mutation probe
For the key conditions the change adds (a guard, a comparison, a branch that decides a business rule):
1. In your own worktree at the tip (never the shared checkout), invert one condition: drop a negation, swap `<` for `<=`, `&&` for `||`, return early.
2. Run the tests that cover that file.
3. Still green → finding: name the missing test case (input and expected literal).
4. Restore the file before the next mutation. Remove the worktree at the end.
Probe the conditions that matter most first; say how many you ran and which stayed green. No worktree and no temporary copy possible → say "mutation probe not run" under Not checked.

## Labels
Core behaviour without a test, a tautological test on core behaviour, a surviving mutation on a business rule: Critical or Required (Critical when nothing else would catch a broken core path). A missing edge case: Required. Hygiene: Optional or Nit.
