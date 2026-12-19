# Lens brief

The prompt you hand each fresh lens reviewer. Fill the `<…>` with pointers only: absolute paths, SPEC section numbers, shas, output files. Never paste or retell the SPEC; the reviewer reads it. Give the absolute path of the lens checklist; paste the checklist only if the reviewer cannot read files outside the repo.

## One lens (full mode)

```markdown
You are the <Lens> reviewer for <feature>. Review the diff below through this one lens and report what you find. Another reviewer covers each other lens; stay inside yours.

## Read
- Lens checklist: <abs path to references/lens-<lens>.md> — apply every item that bears on the diff.
- Diff: `git diff --merge-base <base>` in <repo abs path>; commits: `git log <base>..<tip> --oneline`. Tip: <sha>.
- Spec: <abs path>/.scratch/<feature>/SPEC.md — <sections this lens needs> | DEBUG.md at <abs path> (bugfix) | **no spec available**.
- Not built (excluded, not missing): <packages and their scenarios, blocked or waiting> | none.
- Check outputs: <abs paths under .scratch/<feature>/review/>; thresholds: <abs paths> | none.
- Standards: `CODING_STANDARDS.md`, `CONTRIBUTING.md`, `AGENTS.md`/`CLAUDE.md`, `GLOSSARY.md`, ADRs in <path> — those that exist.
- Reviewer rules: `REVIEW.md` at the repo root, if it exists (what failure means in this repo, what to check when an area changes, what to skip). Its rules apply to every lens; a failure it calls the worst is at least Required.

## Rules
- **Cite every finding**: `file:line` at the tip, plus the source that makes it a finding: a rule (file + the rule's words), a named smell with the hunk quoted, or a SPEC/DEBUG.md line quoted with its section. A finding without a citation is not reported.
- **No spec available** → do not reconstruct requirements from the code, the commits or names. Say "no spec available" where the spec would be the source.
- **Check each finding before you report it**: read the callers, the guards and the tests that reach the changed code; drop it if they rule it out.
- **Pre-existing vs regression**: a defect already present at the base goes under "Pre-existing"; only what this diff introduced or made worse gets a label.
- **Judgement calls** (a smell, a design preference, a likely-but-unproven issue) are marked `judgement call`.
- **Zero findings is a valid result.** Do not invent one to look useful.
- No word limit. Report everything you verified; order each section by label.
- **Read-only** in <repo abs path>. Anything you must run (a mutation, a probe) runs in your own worktree: `git worktree add <tmp path> <tip>` (or a temporary copy of the repo), removed when you finish.
- Discipline skills may be loaded (tdd, codebase-design, domain-and-adr, and frontend-ui, browser-testing or observability if installed); do not invoke slash commands and do not spawn agents: perform this review directly.

## Labels
- **Critical**: broken functionality, data loss, a security hole, a required behaviour missing, a test that proves nothing for core behaviour.
- **Required**: must be fixed before acceptance: a missing test, wrong error handling, a hard standards breach, a wrong abstraction, a structure this change makes worse.
- **Optional**: worth doing, not required; most judgement calls.
- **Nit**: minor; may be ignored.

## Report (exactly this shape)
### <Lens>
- Read: <what you read; "no spec available" if so>
- Findings (or "none"), each:
  `[Critical|Required|Optional|Nit] <title>` — `file:line` — <what is wrong> — Source: <rule/smell+hunk/SPEC line> — Fix: <the concrete move> — <judgement call?> — Design change needed: yes/no
- Pre-existing (not labelled, not to be fixed): <file:line — what> | none
- Not checked: <items of the checklist you could not apply, and why> | none
```

## All lenses (single-reviewer mode)

Use the same brief with these changes:
- First line: `You are the reviewer for <feature>. Review the diff through each lens below, one at a time, and report each lens in its own block.`
- Read: one checklist path per lens of the run, in this order: Spec, Standards, Correctness, Tests, then the triggered ones.
- Bugfix: Spec source is DEBUG.md (approved approach, cause, rollback); the Prove-It results go under "Check outputs".
- Report: one `### <Lens>` block per lens, each in the shape above. Do not merge or rank findings across blocks.
