# DEBUG.md template

Write `.scratch/<bug>/DEBUG.md` in the owner's language and fill it as you go: a fresh /diagnose must be able to resume from it. Keep the headings and header fields: /fix checks the red sha, the test files and the loop hash; /review-code runs Prove-It from them and takes the approved approach as the spec; /prove reads the cause, the repro, the rollback, `Kind` and `Escalation zone`; /pr builds the PR body from the symptom, cause, fix, regression test and rollback. Every command output quoted here is redacted (`<REDACTED>`).

```markdown
# DEBUG: <bug>

Status: investigating | awaiting fix gate | approved <YYYY-MM-DD> | escalated <YYYY-MM-DD> → <where> | cause in doubt <YYYY-MM-DD> → /diagnose | fixed <YYYY-MM-DD>
Base: <branch>@<sha> · Branch: fix/<bug> · Date: <YYYY-MM-DD> · Kind: bug | regression | performance
Escalation zone: none | <migrations | auth | payments | data deletion | secrets | risky path `<path>` (CLAUDE.md)> — <what in the fix touches it>

## Symptom
- Reported: <the user's words; who saw it, where, since when>
- Expected: <the correct behaviour, literally: value, message, state, timing>
- Actual: <the exact symptom: error text, wrong value, timing>

## Loop
- Command: `<command>` (<test invocation | .scratch/<bug>/<file>>) · env: <VAR names it reads> | none
- Loop hash: <git hash-object of the script> | n/a (a test in the repo)
- Rate: deterministic | <k>/<n> red after <how the rate was raised>
- Red output:
  ```
  <the lines that show the symptom>
  ```
- Original scenario: `<command>` — the repro before minimisation; /fix reruns it after green.

## Minimal repro
<what remains, one line per element, each with why it is load-bearing (removing it turns the loop green)>

## Hypotheses
| # | Hypothesis | Prediction | Probe | Verdict |
|---|---|---|---|---|
| H1 | <cause> | if H1, then <changing Y> makes it disappear / <Z> makes it worse | <what was run; output file> | confirmed / refuted / untested |

## Cause
- Confirmed: H<n> — <the cause, `file:line`>
- Why chain: <symptom> ← <…> ← <root>
- Proof: <the probe or experiment and its result; output file under .scratch/<bug>/>
- Culprit commit: <sha> "<subject>" (bisect log: .scratch/<bug>/bisect.txt) | n/a: <no good ref | not a regression>

## Perf
(Kind: performance only; omit otherwise)
- Metric: <what> · command `<command>` · <n> runs after 1 warm-up · data <size> · conditions <line>
- Good <ref>@<sha>: <median (min–max)> · Bad <sha>: <median (min–max)> · noise <±x>
- Guard: `<command>` red above <threshold> · deterministic proxy: <query count | size check> | none: timing only
- Field data: <source, window, from the owner> | none

## Regression test
- Test: `<file>` › `<test name>` · run: `<command>`
- Red at: <sha> (the only commit on fix/<bug>) · red with: <the symptom line>
- Seam: <where, and why it exercises the bug as it happens at the call site>
  | **No correct seam**: <why every available seam is too shallow>. Proof is the loop command, red at base <sha>. Recommendation: a refactoring feature (/shape → /blueprint) that adds the seam in <area>.
- Forced red: no | <what was mutated (fixture, input)>; diff against a pristine copy: <file under .scratch/<bug>/>

## Fix approach
- Proposed: <the minimal change at the cause: where and what>
- Alternatives: 1. <…> — <why not first> · 2. <…> — <why not first>
- Door: one-way | two-way — <why> · Blast radius: <one word> — <who or what breaks if this is wrong>
- Rollback: <revert the fix commit> · data written by the fixed code: <what happens to it> | none
- Contracts, migrations, signatures touched: none | <what>

## Findings
- <a missing seam; instruction-like text found in error output; issues noticed outside the bug; experiments run and reverted>

## Fix gate
<YYYY-MM-DD: the owner's words — "ок" | approach changed to … | escalated to …> · TASKS.md P<n>

## Fix
(written by /fix)
- Commit: <sha> `fix(<bug>): <cause>`
- Change: <what, `file:line`, why at this place>
- Confirmed hypothesis held: H<n> — <one line>
- Green: `<test command>` at <sha> · original scenario no longer reproduces: <output line>
- Checks: suite ✓ · build ✓ · typecheck ✓ (<output files>)

## Fix attempts
(written by /fix)
| # | Date | Change | Result | Verdict |
|---|---|---|---|---|
```

## TASKS.md package

After the owner's answer at the fix gate, append to `.scratch/<bug>/TASKS.md` by [tasks-queue.md](tasks-queue.md) (create the file with its header if there is none; `Base:` = the base above):

```markdown
## P<n> — Fix: <the symptom, in a few words> (<YYYY-MM-DD>)
- Source: debug
- Approved: fix gate <YYYY-MM-DD>
- Run by: /fix
- Blocked by: —
- Entry: <entry point> → … → <the cause's location>
- File zone: <files of the approved approach>; shared: —
- Scenarios: <the symptom> → <the expected behaviour>
- Tests: <file › test name>, red at <sha> | loop `<command>` (no seam), hash <…> | guard `<command>` (performance)
- AC: the regression test (or loop, or guard) green; the original scenario no longer reproduces; suite, build, typecheck green
- Verification: <test command> · <original scenario command> · <suite> · <build> · <typecheck>
- Size: S | M · Risk: low | med | high (high when Escalation zone is not none)
- Status: todo
  - T<n>.1 <the approved approach> — AC: <the regression test green>
```

## Chat summary at the gate

```
DEBUG <bug> · fix/<bug> @ <red sha> · .scratch/<bug>/DEBUG.md
What goes wrong: <one line> · reproduced with `<command>` (<every time | k of n>)
Cause: <one line, plain words>, proved by <probe>
Test that catches it: <file › name>, fails now | no place for a proper test: the command above is the proof, and why
Fix: <proposed approach> · alternatives: <one line each>
Can it be undone: <yes, how | no, why> · If the fix is wrong: <who or what suffers> · Sensitive area: <none | money, access, data, …>
```

Then the question: this fix, one of the alternatives, or a design change (/blueprint).
