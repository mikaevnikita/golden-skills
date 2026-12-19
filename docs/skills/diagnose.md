# /diagnose

> Package: `golden`  ·  Invocation: owner command

Finds the cause of a bug, regression or slowdown, proves it, and locks it with a red regression test. It does not fix anything: a fix written on a guess is the failure this skill prevents. It is the first step of the bug path: /diagnose → [fix gate] → /fix → /review-code → /prove [Gate 2] → /pr. At the fix gate the owner reads one file and approves the approach.

## When to use

- Something that used to work is broken, throws or returns the wrong value.
- A regression between two known refs ("it worked last week").
- A performance bug: something got slow, or a guard threshold is exceeded.
- /fix gave up after three attempts, or acceptance said "the cause is wrong": /diagnose resumes from the existing `DEBUG.md`.

**Not for:** behaviour that was never specified, or a fix that would change a contract, scenario or design. That is a missing requirement and goes to the medium path (/blueprint, or /shape first if there is no SPEC); the skill stops and says so as soon as it sees it. A performance audit is /perf.

## How it works

Runs in the current session, without subagents, so the owner can watch the loop and the hypotheses.

1. **Set up.** Creates `fix/<bug>` from the ref where the bug is seen and starts `.scratch/<bug>/DEBUG.md`.
2. **Loop.** Builds one tight command that goes red on this bug: deterministic, seconds long, asserting the reported symptom, runnable without the owner. No loop, no hypotheses. If the bug will not reproduce on demand, it stops and asks the owner for environment access, a masked artefact, or temporary instrumentation shipped as an ordinary change.
3. **Reproduce and minimise** until everything left in the repro is load-bearing.
4. **Hypotheses.** Posts 3–5 ranked, falsifiable hypotheses, each with a prediction, and carries on without waiting. The owner can re-rank them.
5. **Probe.** One variable per probe, with tagged debug logs or reverted experimental edits; `git bisect run` for regressions. It asks "why?" until the cause is at a `file:line`. Secrets are replaced with `<REDACTED>` everywhere.
6. **Lock it red.** At the correct seam it commits a regression test, alone, that fails with the symptom. With no correct seam it writes no shallow test: the red loop command is the proof, and the missing seam is recorded as a finding.
7. **Fix gate.** Removes all debug leftovers and completes `DEBUG.md`: cause and proof, proposed approach with 1–2 alternatives, blast radius, rollback, and the escalation zone (migrations, auth, payments, data deletion, secrets, risky paths). Then it posts a summary and stops.
8. **Owner's answer.** "ок" or another approach → a package is appended to `.scratch/<bug>/TASKS.md` and the next step is /fix (a fresh session is fine). Escalate → no package, next is /blueprint; the red test stays as evidence.

## Inputs and outputs

| Reads | Writes |
|---|---|
| The owner's symptom and ref | Branch `fix/<bug>` with one red-test commit (or none, if there is no seam) |
| `GLOSSARY.md`, ADRs, `CLAUDE.md`/`AGENTS.md` (commands, risky paths) | `.scratch/<bug>/DEBUG.md` (read by /fix, /review-code, /prove, /pr) |
| An existing `DEBUG.md` when resuming | `.scratch/<bug>/TASKS.md` package for /fix after the gate |
| | Loop scripts, probe outputs and bisect logs under `.scratch/<bug>/` |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `diagnosing-bugs` | Tight loop as the gate before hypotheses; repro and minimisation; 3–5 falsifiable hypotheses shown without blocking; `[DEBUG-xxxx]` log tags; correct seam or "no seam" finding; diff to prove a forced mutation landed; redaction; the HITL loop script template; perf branch (baseline, then bisect) |
| Addy Osmani | `debugging-and-error-recovery` | Stop-the-line; root cause vs symptom; error output as untrusted data; `git bisect run` for regressions |

**Changed or left out:**
- Diagnosis and fix are two skills with an owner gate between them; both sources do them in one.
- Owner-invoked only, so it does not fire on simple questions.
- No safe fallback patterns (Osmani): defaults hide the bug.
- Cannot reproduce → an explicit request to the owner, instead of "document and monitor".

## See also

- /fix — makes the red test green by the approved approach.
- /review-code — runs Prove-It from `DEBUG.md`.
- /prove — short acceptance for a bug.
- `tdd` — the general red-first rule this skill applies to bugs.
- /retro — what would have caught this earlier.
