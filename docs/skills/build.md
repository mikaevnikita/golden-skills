# /build

> Package: `golden`  ·  Invocation: owner command

/build executes an approved plan and ends on a built branch. On the medium path it runs the `TASKS.md` signed at Gate 1, wave by wave: for each package a fresh tester writes the tests red, then a different fresh coder makes them green without touching the tests. On the small path it builds a feature from a mini-spec approved in the same session, test first, one slice at a time. The agent orchestrates: it delegates hands-on work, checks every result mechanically, and asks the owner only when a blocker appears.

## When to use

- /blueprint Gate 1 is approved: SPEC and TASKS carry `Status: approved`.
- A short /shape ended with the owner's "ок" on a mini-spec, which it saved as package P1 in `TASKS.md`.
- Other commands appended approved packages to `TASKS.md` (acceptance remarks, /secure or /perf findings, owner requests) that /build runs.
- A previous run stopped on escalations and the owner has answered them: rerun to continue.

**Not for:** unapproved or hand-edited plans (/blueprint or /shape); bug packages (/fix); redesign (/blueprint); review, thresholds and the PR (/review-code, /prove, /pr).

## How it works

1. **Mode.** Full, degraded (no subagents or worktrees: same checks, run sequentially), or small feature (`TASKS.md` with no design packages: P1 from /shape, then anything appended).
2. **Start checks.** An approved plan, a clean tree outside `.scratch/`, the SPEC §16 commands, and `check` on the base commit; an unexpected red stops the run. It then creates the integration branch `build/<feature>`.
3. **Interfaces first.** A fresh subagent writes the §17 domain interfaces as stubs that throw NotImplemented, from the patch that compiled in /blueprint. Once checked against the SPEC they are frozen.
4. **Each package**, at most three in parallel, each in its own worktree; a [critical piece](../install.md#models-reasoning-and-window) runs on a stronger model:
   - A fresh **tester** writes the package's tests against the interfaces, with expected values taken from the scenarios. The orchestrator checks they fail for the right reason, with 0 skipped.
   - A fresh **coder** makes them green and wires each slice to its entry point. The orchestrator checks that tests and interfaces are unchanged, files stay inside the zone, `check` is green, and the `Entry:` chain exists in code.
   - The coder may return OBJECTION (one round with a fresh tester), STUCK (up to three fresh debuggers) or BLOCKED (escalation).
5. **End of wave.** A merger subagent merges the ready packages; `check`, build and slow commands run on the merged tip. The next wave never starts from red; the owner gets one line per wave.
6. **Escalation.** Triggers: a design change, a slicing error, an unsigned irreversible step, a red that three debuggers cannot fix, a disputed test, a spec ambiguity. It is handled at once, never saved for the end of the wave: the owner gets one line that something is stuck, a fresh refuter looks for the answer in the docs and code, and if there is none the agent asks right away, with options and a recommendation. Only the blocked package and its dependants wait; the rest keeps running.
7. **Finish.** `check` and build on the tip, a Definition of Done per package, and a report of changes, untouched areas and concerns. Next: /review-code.

## Inputs and outputs

| Reads | Writes |
|---|---|
| `.scratch/<feature>/SPEC.md` (approved), or the mini-spec | Branch `build/<feature>` with commits; temporary `build/<feature>-Pn` branches and worktrees |
| `.scratch/<feature>/TASKS.md` (approved packages) | `TASKS.md`: statuses, escalation questions, `owner`/`blocker` packages, build log |
| ADRs, `GLOSSARY.md`, `CODING_STANDARDS.md` | SPEC §13 entries for escalation answers that change the design |
| SPEC §16 commands and fixtures list, `MODELS.md`, `design/interfaces.patch` | Final build report in chat |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `implement-spec` | Fresh subagent per unit of work, worktrees, integration branch, merger subagent, debugging delegated too, context pointers instead of retold context |
| Matt Pocock | `tdd` | Tests only at seams, no tautologies, mocks only at system boundaries |
| Addy Osmani | `.claude/commands/build.md` | Entry gate (spec required, clean tree), autonomous run after one approval, no `git add -A` |
| Addy Osmani | `incremental-implementation` | Commit per green slice; NOTICED BUT NOT TOUCHING |
| Addy Osmani | `test-driven-development` | Test first; a test that passes immediately proves nothing |
| Addy Osmani | `context-engineering` | Restartable session boundaries; CONFUSION / MISSING REQUIREMENT stops work |
| Addy Osmani | `doubt-driven-development` | A fresh-context agent tries to disprove an escalation first |
| Addy Osmani | `agents/test-engineer.md` | The tester's scenario checklist, without the persona |

**Changed or left out:**
- Tester and coder are different fresh agents, and the coder never edits tests (ours).
- Waves and file zones signed at Gate 1 instead of per-ticket scheduling; a semantic merge conflict means a slicing error.
- Checks per slice, package and wave instead of the full suite per task.
- No code review inside the build (Pocock's `implement-spec` runs one); no cross-model refuter.

## See also

- /blueprint — produces the approved plan.
- /review-code — the next step after the build.
- /fix — runs bug packages from /diagnose.
- `tdd` — the test discipline the tester and coder load.
