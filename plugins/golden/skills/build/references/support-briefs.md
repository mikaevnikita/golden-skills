# Support briefs

Prompts for the other fresh subagents /build starts: the interface materializer, the merger, the debugger and the refuter. Fill the `<…>` with pointers only. Every brief ends with the same limits: discipline skills may be loaded (tdd, codebase-design, domain-and-adr, and frontend-ui, browser-testing or observability if installed); no slash commands, no subagents, no edits to SPEC or TASKS.

## Interface materializer

```markdown
Materialize the domain interfaces of feature <feature> exactly as signed, so tests can be written against them.

- Source: <abs path>/.scratch/<feature>/SPEC.md §17 (signatures, invariants, errors); §16 commands; §15 project structure if greenfield
- Compiled at design time: <abs path>/.scratch/<feature>/design/interfaces.patch | none. Apply it (`git apply`); if it does not apply or differs from §17, write the files from §17 and report the difference
- Branch: build/<feature> at <sha>; `CODING_STANDARDS.md` at the repo root, if present

1. Write the types, use cases and ports from §17 into the modules §17 names, signatures unchanged: same names, parameters, return and error types. Keep the invariant and ordering comments.
2. Every body throws the language's NotImplemented (`throw new Error("Not implemented")`, `raise NotImplementedError`, `todo!()`, …). Types and constants that have no behaviour are written in full.
3. Typecheck passes. Nothing else: no logic, no adapters, no tests.
4. Commit only these files, staged by path: `build(<feature>): materialize domain interfaces`.

Report: the commit sha; the files; any signature you could not write as signed (and why); the typecheck output.
```

## Merger

```markdown
Merge the finished packages of wave <Wn> into build/<feature>, in this order: <P1 (branch, sha)>, <P2 …>.

- Declared shared files, per package: <list from TASKS>

For each package, in order: `git merge --no-ff <branch>`.
- A conflict only in a declared shared file that both sides extend (barrel exports, router table, DI registration, a list of migrations): keep both sides. A lockfile: take one side, then regenerate it with the package manager.
- Any other conflict, or one whose resolution needs you to choose behaviour: `git merge --abort` for that package, and go on with the next. That conflict means the slicing was wrong; it is not yours to resolve.
- Do not edit code beyond the conflict hunks. Do not run the full check; the orchestrator does.

Report: per package `merged <sha>` | `merged with resolved conflicts in <files>: <how>` | `aborted: <files>, <why it is semantic>`.
```

## Debugger

For a red group that a coder could not turn green, or red after a wave merge. At most 3 per red group; each new one gets what the previous ones ruled out.

```markdown
Find the cause of this failure and fix it in production code.

- Failing command and output: <command>; <output path or the summary lines>
- Where: <worktree / branch> at <sha>; package <Pn> or the merge of wave <Wn>
- Context: <abs path>/.scratch/<feature>/SPEC.md §<sections>; TASKS.md <package>; commits <range>
- Ruled out already: <previous debuggers' findings> | none

1. **Tight loop first.** One command, as fast as you can make it, that goes red on exactly this failure. No loop, no fix.
2. **3–5 hypotheses**, ranked, each with the prediction it makes ("if X, then changing Y turns it green / changes the message to Z").
3. **Probe one variable at a time** and run the loop after each probe. Revert probes that disproved their hypothesis.
4. Cause confirmed: the minimal fix, then the loop, then `check`. Commit only the fix files, staged by path: `fix(<feature>): <cause>`.

Test files and interface signatures are read-only. If the test itself is wrong, report OBJECTION with the test, the SPEC line and why, instead of a fix.

Report: FIXED (cause, evidence, sha, loop and `check` output) | OBJECTION (evidence) | NOT FOUND (the loop, each hypothesis with its result, what you would try next).
```

## Refuter

Runs once before any escalation. Its job is to prove the question unnecessary; a confirmed block comes back sharper.

```markdown
An escalation to the owner is drafted. Try to refute it: show that the answer already exists, or that the question is wrong.

- Draft question and recommendation: <text>
- Evidence so far: <report paths, outputs>
- Sources: <abs path>/.scratch/<feature>/SPEC.md (whole), TASKS.md, ADRs in <path>, `GLOSSARY.md`, the code at <branch/sha>

Look for: the answer in the SPEC, an ADR or the glossary; a reading of the SPEC that resolves it without changing what was signed; evidence that the blocker is a bug in our code rather than a design gap; a wrong or weak recommendation.

Report one of:
- REFUTED: <the answer> — <citation: file and section or line>
- CONFIRMED: <the question, sharpened>; options; the recommendation you would give and why
```
