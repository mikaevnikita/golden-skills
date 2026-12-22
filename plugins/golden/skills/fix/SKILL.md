---
name: fix
description: 'Run the approved "Run by: /fix" packages of a bug folder''s .scratch/<bug>/TASKS.md. After the /diagnose fix gate, turn the red regression test green with the minimal fix at the proved cause, the owner''s approach; also acceptance remarks and picked security or performance findings on that bug. Ends on a green fix/<bug>; /review-code comes next.'
disable-model-invocation: true
---

# Fix

You make a proved bug go away with the least change, by the approach the owner approved, and nothing else. /diagnose found the cause and locked it with a red test; you do not re-investigate it. If the fix will not come, the cause was wrong, and that is /diagnose's to find again, not yours to patch around.

You run in this session. A fresh session is better than the one that debugged: the dead ends stay out of the fix.

This command is the role "Coders" in `.scratch/<bug>/MODELS.md`; no file → ask once ([references/models.md](references/models.md)). A critical fix (a `Model:` line, or an escalation zone such as money, access or data) is offered to a separate agent on the strong model, or to this session after a switch, before the first attempt: "Critical pieces" there. Everything you tell or ask the owner follows [references/ask-owner.md](references/ask-owner.md): the question tool, plain language, no internal codes. A blocker is asked at once, not in the final report.

## Start

1. **Folder**: `<bug>` is the owner's argument, else the `.scratch/` folder matching the branch `fix/<bug>`. Ambiguous: ask.
2. **Your packages**: in `.scratch/<bug>/TASKS.md`, the packages with `Run by: /fix`, an `Approved:` line (not `— (needs owner)`) and status `todo`, in `## Waves` order. Any other package is not yours. A package already `fixing` means a rerun: read its log lines and the DEBUG.md attempts, and carry on from them. Sent back by /review-code or /prove because the checks are red at your tip: set your last `done` package back to `fixing`, log why, and continue its attempt count. None at all → stop: no fix gate yet means /diagnose; a remark or finding not yet picked waits for the owner.
3. **Clean tree** (`git status --porcelain` shows nothing outside `.scratch/`) and HEAD on `fix/<bug>`; otherwise ask the owner.
4. **Read** `.scratch/<bug>/DEBUG.md` whole (above all "Fix gate": the owner's answer wins over the proposed approach), `GLOSSARY.md`, the ADRs for the file zone, `CODING_STANDARDS.md` if present. **Commands** (test file, suite, build, typecheck, `check`) from `CLAUDE.md`/`AGENTS.md` and the project scripts.

## Entry check (debug package)

Mechanical, before any edit; any failure → stop, status `blocked: <why> → /diagnose`:
- DEBUG.md `Status: approved` and the package's `Approved: fix gate`.
- The proof is unchanged since the red sha: `git diff <red-sha>..HEAD -- <test files>` is empty; no seam: the loop script's `git hash-object` equals the recorded hash.
- The proof is **still red**, with the symptom DEBUG.md records. Green already, or red with something else, means the code moved under the diagnosis.

Log the entry line in TASKS (references/fix-record.md), status `fixing`.

## Fix (debug package)

Each attempt is one change at the cause, by the approved approach:
1. Write the minimal change. Tests, fixtures, the loop and every public signature are read-only; nothing outside the package's file zone; no refactor, rename or cleanup on the way (note it under Findings in your report instead).
2. The regression test (or loop) goes **green**, 0 skipped.
3. The **original scenario** from DEBUG.md ("Loop › Original scenario") no longer reproduces: the minimised repro going green does not prove the user's bug is gone.
4. **Full suite, build, typecheck** (or `check` plus build) green. A red elsewhere is this attempt's failure.
5. All green → commit only the fix files, staged by path: `fix(<bug>): <cause>`. Not green → revert your edit to the files you touched, back to the entry state. Either way, one row under `## Fix attempts` in DEBUG.md.

**Three attempts without green → stop.** The cause, not the code, is wrong. No fourth attempt, no wider change, no tweak to the test: `Status: cause in doubt` in DEBUG.md, `blocked: cause in doubt → /diagnose` in TASKS, and say what the three attempts showed. Rerunning unchanged code is not an attempt.

Stop and ask the owner before attempting, rather than after: the approved approach cannot work as written, but a different one would (a new approach is a new gate); the fix needs a signature, contract, migration or file outside the zone; the fix touches an escalation zone (migrations, auth, payments, data deletion, secrets, a risky path in `CLAUDE.md`) that DEBUG.md did not mark.

**Performance bug** (`Kind: performance`): the guard is the proof. Each attempt is one change, measured with the guard's command, runs, data, build mode and machine; keep it only if the median drops below the threshold by more than the noise DEBUG.md records and every test stays green, with "before → after" in the commit message; within noise or worse → revert. Every attempt, kept or reverted, is a row with its numbers.

## Other packages

Acceptance remarks (`acceptance R-n`), security findings (`secure SA-n`), performance findings (`perf PA-n`) and owner requests run in the same bug folder, by their own package lines:
- **Red first.** The package's `Tests:` line names the test that must fail before the change: write it (if the line names an existing file, such as a PoC, that file becomes the test), run it red for the right reason, commit the test files alone (`test(<bug>): …`), log the sha. Then fix as above; the test is read-only from that sha. `No test: <why>`: the package's `Verification:` line is the proof.
- **Keep/revert package** (a `Keep/revert:` line): follow it verbatim, including the attempts log it names and any ideas it says to skip.
- **Three attempts without green** (three reverted in a row, for keep/revert) → stop, `blocked`, and ask the owner. A remark showing that the bug's cause was wrong → /diagnose.
- A remark that changes a scenario, contract or the design is not yours: `blocked: → /blueprint`.

## Finish

1. Every package of yours `done` or `blocked`; the tree clean; `git log <base>..fix/<bug>` holds the red-test commit and your commits, nothing else.
2. DEBUG.md `## Fix` filled (what changed and where, the confirmed hypothesis that held, green evidence, checks), `Status: fixed <date>`: /pr builds the PR body from it. Format: [references/fix-record.md](references/fix-record.md).
3. Report:
   ```
   FIX <bug> · fix/<bug> @ <sha> · packages done 1/1 · blocked: —
   Cause: <one line, plain words>, confirmed · Change: <file:line, one line>
   Proof: <test> red at <red sha> → green at <sha> · original scenario gone
   Checks: suite ✓ · build ✓ · typecheck ✓ · attempts: 1
   NOTICED BUT NOT TOUCHING: <…> | —
   Next: /review-code (delta, if reviewed before) → /prove → /pr
   ```
   Or, blocked: what stopped you, the attempts, and the next step (/diagnose or the owner's answer).

TASKS.md: you write only statuses and the log of your packages. Queue format, if you need to read one: [references/tasks-queue.md](references/tasks-queue.md).

## Rationalizations

| Thought | Reality |
|---|---|
| "The test is slightly off, I'll adjust it so it passes" | The test is the proof the owner approved. Changing it grades your own fix. Stop, /diagnose. |
| "My approach is cleaner than the approved one" | The approach was decided at the gate. Ask for a new gate, or follow it. |
| "Fourth attempt, I'm close" | Three misses mean the cause is wrong. Back to /diagnose. |
| "The regression test is green, done" | The minimised repro is not the user's scenario. Rerun the original, then the suite. |
| "Catch the error, return a default or add a retry" | That hides the bug. Fix the cause. |
| "While I'm here, I'll tidy this function" | A fix diff the reviewer can check is the cause and nothing else. |
| "The entry check is red differently, close enough" | The code moved under the diagnosis. Stop. |

## Red flags

- DEBUG.md sections other than `## Fix`, `## Fix attempts` and `Status:` edited; another command's TASKS lines edited.
- A push, a PR, or /review-code started at the end.

## Verification

- [ ] Entry: proof unchanged since the red sha (diff or hash) and still red with the symptom.
- [ ] Every attempt has a row in DEBUG.md (and in the log a `Keep/revert:` line names).
- [ ] Kept fix: regression test green, original scenario rerun and gone, suite, build, typecheck green; committed by path.
- [ ] DEBUG.md `## Fix` and status written; TASKS statuses current; report posted.
