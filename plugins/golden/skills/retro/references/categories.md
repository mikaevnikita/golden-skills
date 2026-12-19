# Categories

Eight categories: seven from the original retro, plus noisy checks. Each names the **moment** that makes it a candidate, the fix, and where the fix goes ([where-things-go.md](where-things-go.md)). A category without such a moment stays empty.

## 1. Navigation

**Moment**: the agent took many calls to find a file or a fact (a run of greps and reads before the right file); it edited the wrong one of two similar files; a hidden dependency between files surprised it (changed A, B broke, nothing linked them).
**Fix**: a **navigation pointer** from a file the agent already reads, worded with the trigger ("Billing rules: `docs/billing.md`, read before touching `src/invoice/`"); for a hidden dependency, make it visible: a test that fails, a type that links them, a "when X changes, check Y" line in `REVIEW.md`.
**Where**: the nearest file already read in that situation (a doc, a module README, `CODING_STANDARDS.md` for the reviewer); `CLAUDE.md` only if it passes the line test.

## 2. Automated checks

**Moment**: a mistake a tool could have caught (a type, a lint rule, a test, an import rule, a filesystem rule); a REVIEW-REPORT finding a linter could have raised; the same bug in two merged PRs; a red base found by /build; `check` that failed one of its requirements in the session (did not run from a fresh clone, took far over ~2 minutes, buried the failures, exited 0 on a failure).
**Fix**: first look for what exists: a script, a linter rule or a CI job that is present but unwired or broken → **wire it**. Otherwise the cheapest deterministic check the repo's language and guardrail allow: a custom lint rule, a stricter type, a regression test, an import rule, a pre-commit hook, a CI job. A recurring bug becomes a test, a lint rule, or a `REVIEW.md` line when no tool can see it.
**Standing finding**: no guardrail at all (no `check`, no pre-commit hook, no CI job running lint, typecheck and tests). The moment is the session's mistake that nothing caught; the absence is reported once, as its own candidate.
**Where**: into `check`, so every session and every skill runs it.

## 3. Coding standards

**Moment**: the reviewer missed a mistake (found later at acceptance, by the owner, in a merged PR's comments); a standards finding the coder kept repeating; a rule in `CODING_STANDARDS.md` the reviewer misread or that contradicts the code.
**Fix**: classify first. **Mechanical** (a fixed pattern, a banned API, an import shape, a file location) → category 2, a check, full stop. **Judgement** (consistency across files, matching the surrounding style, a domain convention) → a rule with its reason and a short good/bad example. Also: clarify a rule that was misread, delete one that is dead.
**Where**: `CODING_STANDARDS.md` (the file is created by the first judgement finding); area-specific reviewer rules in root `REVIEW.md`.

## 4. Bloated CLAUDE.md / AGENTS.md

**Moment**: the file is over ~40 lines, in the repo or global; the session ignored or misapplied a line in it; a line restates what a config or `--help` already says.
**Fix**: move steering out: mechanical → a check, detailed or taste → `CODING_STANDARDS.md`, process → skills, terms → `GLOSSARY.md`, decision history → ADRs. Keep the layout in where-things-go.md. Each remaining line has its "because".
**Where**: the destinations above; the file shrinks.

## 5. Tool economy

**Moment**: a call that cost a lot for what it returned (a test run printing thousands of lines for one failure, a full-repo grep, a CLI or MCP tool dumping a whole object when one field was needed); the same expensive call repeated.
**Fix**: a quieter command (a reporter that prints failures only, a test-one-file command, a bounded search), a script that returns just the field, a flag on the custom tool. Put the cheaper command where the agent already looks for commands.
**Where**: the `Commands` block in `CLAUDE.md`, the project scripts, the tool itself.

## 6. No-ops

**Moment**: steering files are large, and a line in them changed nothing in the session: the model does it by default ("write clean code", "be careful"), or the line describes a branch that never fires.
**Fix**: delete the whole sentence. One session cannot prove a line is a no-op: offer it as a candidate for the deletion test, with the evidence that the default already does it. The `Behaviour` block in `CLAUDE.md` stays only if the model errs without it; a rule with no such evidence is a no-op candidate.
**Where**: the file the line lives in.

## 7. Information access

**Moment**: a crucial fact was out of the agent's reach: server logs, the failing CI job's output, a database's state, a third-party API's response, how to start the app; the agent guessed or asked the owner for what a command could show.
**Fix**: widen access: tee the dev server log to a file and point to it, `gh run view <id> --log-failed` for CI, read-only credentials or an MCP to a service, a seed script. The **run recipe** belongs here: when an agent could not launch the app (ACCEPTANCE.md `not walked: <why>`, or a launch struggle in the log), write the recipe that runs it from a fresh clone (install, env, migrate or seed, start, the URL or port) in the `Commands` block; /prove's walker uses it.
**Risky paths** too: ACCEPTANCE.md says `risky paths: not declared in CLAUDE.md`, or a change to auth, payments, migrations or data deletion went through as low risk → propose the list of risky paths in `CLAUDE.md`, from what the session touched and the owner confirms; /prove and /diagnose read it.
**Where**: `CLAUDE.md` `Commands` and `How we work`, docs, tool config.

## 8. Noisy checks

**Moment**, only from the session's facts: a check fired on correct code; the agent bypassed or silenced it (`eslint-disable`, `@ts-ignore`, `--no-verify`, `skip`/`.only`, a loosened threshold); a flaky test retried until green; a check so slow it was skipped.
**Fix**: remove or weaken the rule, fix the flake, move the slow part to its own named command outside `check`. A check that fires constantly on good code costs more than it catches. The bypass itself, if it hid a real problem, is also a candidate for category 2.
**Where**: the check's config; `check`.

## Severity

Cost × likelihood of recurrence, not loudness.
- **Cost**: tokens and time lost; a defect that reached review, acceptance, a merged PR or production; an owner interrupted.
- **Recurrence**: every session in this repo meets it (high); this area or this kind of task (medium); a one-off (low).
- Give the fix's own cost separately: effort to build it, and the context load it adds (a `CLAUDE.md` line costs on every turn; a check costs nothing in context).
