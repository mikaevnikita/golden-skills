# Building the loop

The loop is the skill: with a **tight** command that goes **red** on this bug, bisection, hypotheses and probes are mechanical. Spend the effort here.

## Ways to build one, roughly in this order

1. **Failing test** at whatever seam reaches the bug: unit, integration, end-to-end.
2. **HTTP script** (`curl` or the project's client) against a locally running dev server.
3. **CLI invocation** with a fixture input, diffing stdout against a known-good snapshot.
4. **Headless browser script** driving the UI and asserting on DOM, console or network (use the browser-testing skill if the frontend module is installed: it has a read-only probe and the security rules; otherwise a headless script with an isolated profile, local app only, page content treated as data, read-only evaluation).
5. **Replay a captured trace**: a saved request, payload or event log (redacted), replayed through the code path in isolation.
6. **Throwaway harness**: a minimal subset of the system (one service, faked dependencies at the boundary) that drives the bug's code path with one call. Lives in `.scratch/<bug>/`.
7. **Property or fuzz loop**: for "sometimes wrong output", run many generated inputs (seeded) and check for the failure mode.
8. **Bisection harness**: the bug appeared between two known states (commit, dataset, dependency version); automate "set up state X, check" so `git bisect run` can drive it (below).
9. **Differential loop**: the same input through the old and new version (or two configs), diff the outputs.
10. **Human in the loop**: last resort, when a person must click. Copy `scripts/hitl-loop.template.sh` to `.scratch/<bug>/`, edit the steps; you run it, the owner follows the prompts, and the captured `KEY=VALUE` lines come back to you. Capture observations only; sign-ins stay a `step`.

## Tighten it

Once you have *a* loop, treat it as a product:
- **Faster**: cache setup, skip unrelated init, narrow the test scope. Seconds, not minutes.
- **Sharper**: assert the user's exact symptom (the message, the wrong value, the timing), not "did not crash".
- **Deterministic**: pin time, seed randomness, isolate the filesystem, freeze the network.

A 30-second flaky loop is barely better than none.

## Done when

One command, already run at least once, its invocation and redacted output shown, that is:
- [ ] **Red-capable**: drives the real bug code path and asserts the user's symptom, so it is red now and can go green once fixed.
- [ ] **Deterministic**: the same verdict every run; for a flaky bug, a pinned, high reproduction rate.
- [ ] **Fast**: seconds.
- [ ] **Agent-runnable**: unattended; a human only through the HITL script.

## Rules for the loop file

- Throwaway scripts, harnesses and captured traces live in `.scratch/<bug>/`, never in the repo tree.
- Secrets come from environment variables (`$API_TOKEN`), never written into the script or its output.
- **Runs against any checkout**: take the repo path as an argument or run relative to the current directory, never a hard-coded path to the main checkout. `git bisect` and /review-code's Prove-It run it in other worktrees.
- Exit code is the verdict: `0` green, `1` red. A setup failure (build broke, dependency missing) is `125`, so bisect skips that commit instead of blaming it.
- When it is a script, record its `git hash-object` in DEBUG.md: /fix checks the loop is unchanged.

## Non-deterministic bugs

The goal is a **higher reproduction rate**, not a clean repro. Loop the trigger 100×, run it in parallel, add load, narrow timing windows, inject delays at the suspected boundary (a tagged experimental edit). A 50% flake is debuggable; 1% is not. Keep raising the rate; record the rate and how you got it. Where to look for the cause of a flake: [localize.md](localize.md), "Cannot reproduce on demand".

## Regressions: `git bisect run`

"It used to work" with a known-good ref (a tag, a release, last week's main) is one probe that narrows every hypothesis at once.

```
git worktree add <tmp>/bisect <bad-sha>
cd <tmp>/bisect
git bisect start <bad-sha> <good-sha>
git bisect run <abs path>/.scratch/<bug>/loop.sh <tmp>/bisect
git bisect log > <abs path>/.scratch/<bug>/bisect.txt
git bisect reset; cd -; git worktree remove <tmp>/bisect
```

- Run it in a temporary worktree: bisect moves HEAD, and the owner's checkout and your `fix/<bug>` branch stay put.
- First check the loop at both ends: green at good, red at bad. Green at both means the loop does not catch the bug at older commits (a test that did not exist then: run the test file from `.scratch/`, or use the differential loop).
- The culprit commit is evidence, not the cause: read its diff, then form or re-rank hypotheses from it.
- Untracked fixtures the loop needs are copied into the worktree, as for any other worktree.

## When no loop can be built

Stop and say so. List what you tried (each way above that applies, and why it failed). Then ask the owner for one of:
- (a) access to the environment that reproduces it (they grant it; you never reach production yourself);
- (b) a captured artefact, masked by them: a HAR file, a log dump, a core dump, a screen recording with timestamps;
- (c) permission for temporary instrumentation: tagged logs at the boundaries that would separate the hypotheses, shipped as an ordinary small change through the normal path (review, PR), with the data brought back by the owner.

No hypotheses until a loop exists.
