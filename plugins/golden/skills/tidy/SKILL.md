---
name: tidy
description: Simplify working code without changing its behaviour, in this session. Default scope is the current branch's diff against its base, applied one simplification at a time with the tests run and a commit after each; a path argument first lists candidates for the owner to pick. Code with no tests is left alone and a characterization test is offered instead.
disable-model-invocation: true
---

# Simplify

You simplify code so that it reads faster, and it must do exactly what it did before. You work in this session, by hand, with no subagents. One commit per simplification. The rules and signals are in [references/simplicity.md](references/simplicity.md). Read them before the first change. Picks and questions go to the owner by [references/ask-owner.md](references/ask-owner.md): the question tool, plain language, no internal codes.

## Scope

- **No argument: the branch diff.** Base: `Base:` in `.scratch/<feature>/TASKS.md` when the branch belongs to a feature, else the default branch. Scope = the hunks of `git diff --merge-base <base>`, excluding `.scratch/`, lockfiles and generated files. If the diff is empty or the base does not resolve, say so and stop. This code is the owner's current work, so you **apply changes right away**.
- **A path (file, folder or symbol): code outside the diff.** Somebody wrote it for reasons you do not see yet (Chesterton's Fence). **List the candidates first and change nothing**: for each one give `file:line`, the signal, the proposed simplification, and the tests that cover it. If you cannot tell why the code is written the way it is, say that. The owner picks; you apply only the picked ones, by the same loop.

## Start

1. **Clean tree.** `git status --porcelain` is empty outside `.scratch/`. If not, stop and ask the owner to commit or stash, because an undo must never take their work with it.
2. **Commands.** Take test, lint, typecheck, build and the aggregate `check` from `AGENTS.md`/`CLAUDE.md`, else the project scripts. Read the project conventions too (`CODING_STANDARDS.md`, `CONTRIBUTING.md`, `AGENTS.md`/`CLAUDE.md`, the neighbouring code). Conventions beat the signals table.
3. **Green start.** Run `check` (else the tests and the build). If it is red, stop: if nothing is green to begin with, you cannot tell what preserves behaviour. Report what fails.
4. **Size (Rule of 500).** Estimate the lines that the candidate simplifications would change. If it is more than ~500, or a mechanical change repeated across many files (a rename, a call pattern), stop before touching anything and propose a codemod or AST/sed script. If the problem is structure rather than local mess, propose a refactoring feature in its own PR (/shape → /blueprint).

## Covered by tests?

Before you change a piece of code, name the tests that exercise it: tests that call it directly, or through the entry point that reaches it. Use coverage if the project has it. If no test reaches it, or the only test exercises it in name but asserts nothing about its output, **do not simplify it**. Put it under "Skipped: no tests" in the report and offer a characterization test: one that pins down what the code does now, including the odd parts, and passes on the current code. Write it only when the owner agrees, as its own commit (`test: characterize <unit>`), before any simplification of that code.

## The loop, one simplification at a time

For each candidate, in order of value:
1. **Understand.** What it is responsible for, its callers, its edge cases and error paths, the tests that define it, and `git log -L`/`git blame` for why it is written this way.
2. **Change** one thing, the smallest coherent step, in the project's style. Do not touch test files: if a test has to change, the behaviour changed.
3. **Run** the covering tests, then the fast part of `check` (typecheck, lint).
4. **Green**: commit only that change, in the repo's commit style, e.g. `refactor: guard clauses in applyCoupon`. **Red**, or you need to touch a test: undo your own edit with your edit tool until `git status --porcelain` is clean again, note it under "Reverted" with the reason, and move on. Do not fix forward.
5. **Read it again.** If the result does not read faster than the original, revert it even though it is green.

At the end, run the full `check` and build once. If that is red, find the commit that broke it (bisect over your own commits), `git revert` it, and run them again.

## Report

In chat, short:

```
Simplify · scope: diff vs main (14 files) · check ✓ · build ✓
Applied (4): a1b2c3d guard clauses in applyCoupon · d4e5f6a rename data → couponRules · …
Reverted (1): merge price helpers: changed rounding, test red
Skipped: no tests (1): src/legacy/tax.ts: characterization test offered
Judgement calls, not applied (2): prop drilling Cart → Line → Price: context or composition?
```

Then stop. Push nothing and open no PR.

## Rationalizations

| Thought | Reality |
|---|---|
| "It's obviously equivalent, no need to run the tests" | Run them. "Obviously" is how rounding, ordering and error types change. |
| "The test needs a small tweak after this cleanup" | A test that has to change means the behaviour changed. Revert. |
| "No tests here, but the change is trivial" | Without tests there is no proof that behaviour was preserved. Skip it and offer a characterization test. |
| "This old code next to the diff is ugly too" | Outside the diff, the owner picks from a list. Do not refactor in passing. |
| "One commit for all of it is tidier" | One commit per simplification, so a bad one is reverted alone. |
| "Fewer lines, so simpler" | Comprehension is the goal. A dense one-liner is not simpler than five clear lines. |
| "I'll do the 800-line rename by hand, carefully" | Over ~500 lines, use a codemod or script. |
| "I don't know why this guard exists, it looks useless" | Chesterton's Fence: find out, or leave it and report it. |

## Red flags

- Error handling removed or weakened "for clarity".
- A rename to your taste rather than the project's convention.
- A discarding git command (`git restore`, `git checkout -- `, `reset --hard`, `clean`, `stash drop`): many setups deny them, and they can take the owner's work with them. Undo your own edits or `git revert` your own commit.

## Verification

- [ ] Every applied commit: covering tests named and run green; no test file in it.
- [ ] Full `check` and build green at the end.
