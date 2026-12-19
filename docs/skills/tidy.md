# /tidy

> Package: `golden`  ·  Invocation: owner command

Models over-engineer, and working code often reads slower than it should. /tidy simplifies code without changing what it does: one simplification at a time, tests run after each, one commit per change. It is a light manual command that runs in the current session with no subagents. It is not a step on any path: the owner runs it when they want to, usually on the branch diff before /review-code, or on older code they point it at.

## When to use

- The branch works and is green, but the new code is nested, duplicated or hard to read.
- You want a specific file, folder or symbol cleaned up and want to choose from a list first.
- After a fix or a feature, before review, to cut obvious noise from the diff.

**Not for:** finding bugs or checking the code against the SPEC (/review-code); structural problems such as wrong module boundaries (a refactoring feature through /shape and /blueprint); changes over about 500 lines or the same mechanical change across many files (a codemod or script; the skill stops and proposes one); performance work (/perf).

## How it works

1. **Scope.** With no argument, the branch diff against its base; changes there are applied directly, because it is the owner's current work. With a path argument, code outside the diff: the skill first lists candidates (`file:line`, signal, proposed change, covering tests) and changes nothing until the owner picks.
2. **Start.** A clean tree and a green `check` are required; without a green start there is no way to prove behaviour was preserved. Project conventions beat the skill's signals table. If the change would exceed about 500 lines, it stops and proposes a codemod or a refactoring feature.
3. **Coverage.** Before each change it names the tests that reach the code. Untested code is skipped, and a characterization test is offered; it is written only with the owner's yes, as its own commit.
4. **Loop.** For each candidate: understand why it is written this way, make one change, run the covering tests. Green: commit that change alone. Red, or a test would need to change: undo the edit, note it under "Reverted" and move on, without fixing forward. A change that does not read faster than the original is reverted even when green.
5. **Finish.** Full `check` and build once; if red, the skill reverts its own breaking commit. It posts a short report (applied, reverted, skipped for lack of tests, judgement calls not applied) and stops. Nothing is pushed.

## Inputs and outputs

| Reads | Writes |
|---|---|
| Branch diff against its base, or the owner's path | One `refactor:` commit per simplification on the current branch |
| `CODING_STANDARDS.md`, `CONTRIBUTING.md`, `AGENTS.md`/`CLAUDE.md`, neighbouring code | Optional `test: characterize <unit>` commits, owner-approved |
| `check`, tests, lint, typecheck, build | Chat report; no files in `.scratch/` |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | — | — |
| Addy Osmani | `code-simplification` | Preserve behaviour exactly; project conventions win; clarity over cleverness; Chesterton's Fence; one change at a time with tests and revert on red; the signals-to-simplification table; revert a "simplification" that reads worse; the Rule of 500 (large changes go to automation) |

**Changed or left out:**
- Default scope is the branch diff; code outside it only as a list the owner picks from.
- Untested code is left alone and a characterization test is offered instead.
- Runs only from a green `check`. Addy's red flag "a test had to change" is a hard rule: test files are never part of a simplification commit.
- Red means revert, not fix forward. Judgement calls (prop drilling, module boundaries) are reported, not applied.
- No discarding git commands; edits are undone by hand and commits with `git revert`.
- Addy's tutorial sections and per-language examples are left out: the model already knows them.

## See also

- /review-code — the fresh-eyes review; its Standards lens and fixer use the same simplicity rules.
- /shape, /blueprint — where a structural refactoring goes when tidying is not enough.
- `codebase-design` — design vocabulary for the judgement calls /tidy leaves alone.
