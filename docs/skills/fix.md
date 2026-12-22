# /fix

> Package: `golden`  ·  Invocation: owner command

Turns a proved bug's red regression test green with the smallest change at the cause, by the approach the owner approved at the fix gate, and nothing else. Bug path: /diagnose → [fix gate] → /fix → /review-code → /prove [Gate 2] → /pr. It does not re-investigate: if the fix will not come, the cause was wrong and goes back to /diagnose. It also runs other approved packages in a bug folder: acceptance remarks, picked security or performance findings, and owner requests.

## When to use

- /diagnose has stopped at the fix gate and the owner answered "ок" or gave another approach.
- /prove on a bug found remarks and the owner picked some (`acceptance R-n`).
- A picked /secure or /perf finding on that bug sits in `TASKS.md` with `Run by: /fix`.
- /review-code or /prove sent the bug back because the checks are red at the tip.

**Not for:** a bug with no fix gate yet (/diagnose). Feature work and `Run by: /build` packages (/build). A remark that changes a scenario, contract or the design (/blueprint). Cleanup found on the way (/tidy).

## How it works

Runs in the current session; a fresh one is better than the one that debugged. For a [critical fix](../install.md#models-reasoning-and-window) it offers a separate agent on the strong model or a switch of the session.

1. **Find the work.** Takes `<bug>` from the argument or the `fix/<bug>` branch and picks only approved `Run by: /fix` packages from `.scratch/<bug>/TASKS.md`. If there are none, it stops.
2. **Entry check**, before any edit: the regression test has not changed since the red sha and is still red with the recorded symptom. Otherwise it goes back to /diagnose.
3. **Attempt.** One minimal change at the cause; tests and public signatures are read-only. An attempt counts as green only when the regression test passes, the original un-minimised scenario no longer reproduces, and the full suite, build and typecheck pass. Green → commit; not green → revert. Every attempt is recorded in `DEBUG.md`.
4. **Three attempts without green → stop.** No fourth try and no wider change: the bug goes back to /diagnose.
5. **Asks the owner before attempting** when the approved approach cannot work as written, the fix needs a signature, contract, migration or file outside the zone, or it touches an unmarked escalation zone (migrations, auth, payments, data deletion, secrets, risky paths).
6. **Performance bugs.** A change is kept only if the guard's median drops below the threshold by more than the noise.
7. **Other packages.** Red test first, committed alone, then the fix; or a `Keep/revert:` line followed verbatim. Three misses → stop and ask.
8. **Finish.** Fills `## Fix` in `DEBUG.md` (what changed, the hypothesis that held, green evidence), sets `Status: fixed` and posts a short report. Next: /review-code. It does not push.

## Inputs and outputs

| Reads | Writes |
|---|---|
| `.scratch/<bug>/TASKS.md` (packages `Run by: /fix`) | Fix commits on `fix/<bug>`; red-test commits for non-debug packages |
| `.scratch/<bug>/DEBUG.md` (cause, approved approach, red sha, loop hash) | `DEBUG.md`: `## Fix attempts`, `## Fix`, `Status:` only |
| `GLOSSARY.md`, ADRs, `CODING_STANDARDS.md`, `CLAUDE.md`/`AGENTS.md` | Statuses and log lines of its own packages in `TASKS.md` |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `diagnosing-bugs` (phases 5–6) | Fix against the regression test, then rerun the original un-minimised scenario; record the hypothesis that held |
| Addy Osmani | `debugging-and-error-recovery` (steps 4–6) | Fix the root cause, not the symptom; verify end to end with the full suite and build |

**Changed or left out:**
- A separate skill after an owner gate; both sources fix inside the debugging skill.
- The test is frozen at the red sha and checked mechanically on entry, so the fix cannot grade itself.
- Three attempts without green send the bug back to /diagnose instead of widening the change.
- Not a mode of /build: its entry is too heavy for one bug.
- No safe fallbacks: a default hides the bug.

## See also

- /diagnose — proves the cause and writes the red test this skill turns green.
- /review-code — fresh review with the Prove-It check from `DEBUG.md`.
- /prove — acceptance for the bug (Gate 2).
- /pr — builds the PR body from `DEBUG.md`.
- `tdd` — red before green, read-only tests.
