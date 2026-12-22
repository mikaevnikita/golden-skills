---
name: review-code
description: Review a finished build on fresh eyes after /build, /fix, or a small-feature build. One fresh reviewer per lens (spec, standards, correctness, tests; security, performance, accessibility when triggered), fixes, an automatic repeat review of the fixes by a fresh subagent, and the result in .scratch/<feature>/REVIEW-REPORT.md. /prove comes next.
disable-model-invocation: true
---

# Review

You are the **orchestrator**. Fresh reviewers read the diff, one per **lens**; you never review it yourself. The author's context holds every assumption that shaped the code, so a review run in it is confirmation bias. You pin the diff, run the checks once, brief the lenses with **pointers** (absolute paths, SPEC sections, shas, output files, the root `REVIEW.md` of reviewer rules if the repo has one), verify their citations, have the fixes made and reviewed again, and write REVIEW-REPORT.md. You do not write TASKS.md and nothing goes into a PR.

Each subagent starts with the model and reasoning of its role from `.scratch/<feature>/MODELS.md`; no file → ask once, before the gate ([references/models.md](references/models.md)). Everything you tell or ask the owner follows [references/ask-owner.md](references/ask-owner.md): the question tool, plain language, no internal codes.

## Pick the mode

- **Full**: `.scratch/<feature>/TASKS.md` has `design` packages and subagents are available. One fresh subagent per lens, in parallel.
- **Single reviewer**: a small feature (TASKS.md with no `design` packages) or a **bugfix** (`.scratch/<bug>/DEBUG.md` exists). One fresh subagent carries every lens of the run in one brief. A bugfix adds the Prove-It check.
- **No subagents**: read [references/degraded-mode.md](references/degraded-mode.md). If this session wrote any of the code, ask the owner to `/clear` and run `/review-code` again first.

`<feature>` is the owner's argument, else the `.scratch/` folder matching the branch (`build/<feature>`, `fix/<bug>`). Ambiguous: ask.

## Entry gate

All of these, before any subagent starts:
1. **Clean tree**: `git status --porcelain` shows nothing outside `.scratch/`. HEAD is the tip under review (`build/<feature>` or `fix/<bug>`). Write down the tip sha.
2. **Finished build.** Medium: every package in TASKS is `done`, `blocked: Q-n` or `waiting`; any other status → stop, back to /build. Blocked and waiting packages are **not built**: their scenarios go into the Spec brief as excluded, not missing. A review of an unfinished build reads every unbuilt part as a failure.
3. **Base**: TASKS `Base:`; bugfix: the base in DEBUG.md, else the default branch. **Rerun**: a final REVIEW-REPORT.md whose "Tip after fixes" is HEAD means this is already reviewed: say so and stop. An older tip means a delta review (e.g. after acceptance remarks): base = that tip; rename the old file `REVIEW-REPORT-<n>.md`.
4. **Diff** = `git diff --merge-base <base>`, plus `git log <base>..HEAD --oneline`. Empty, or the ref does not resolve: stop here, not inside the lenses.
5. **Checks, once.** Commands from SPEC §16, else `AGENTS.md`/`CLAUDE.md` and the project scripts: `check`, build, the slow commands §16 keeps out of `check`, and any of suite, typecheck, lint that `check` does not include. Save each output to `.scratch/<feature>/review/<name>.txt`. Red, or a compile error → stop: back to /build (feature) or /fix (bugfix). Skipped tests are not red; they go into the Tests brief.
6. **Thresholds** (SPEC §23): run every command that runs locally, as many times as the row says; save the outputs. A row with no command, or one needing an environment you lack, is `not measured`. Never estimate a number.
7. **Bugfix: Prove-It**, mechanically. The regression test files are unchanged since the DEBUG.md sha (`git diff <sha>..HEAD -- <test files>` is empty); at that sha, in a temporary worktree, the test is red with the symptom DEBUG.md records; at HEAD it is green. No seam (DEBUG.md has a loop command instead): the same with the loop command. A failure here is a Critical finding.

## Choose the lenses

**Permanent**: Spec, Standards, Correctness, Tests. **Triggered**, from the diff and the SPEC:
- **Security**: untrusted input, auth or permissions, personal or payment data, secrets or config, file paths or outbound URLs from data, crypto, LLM calls, a new or updated dependency (lockfile change), or SPEC §24 names a sensitive area.
- **Performance**: database queries, loops over data that grows, list endpoints, caching, hot paths, new frontend dependencies, or performance rows in §23.
- **Accessibility**: only when the diff touches UI (markup, components, styles); a diff without UI never gets it. A diff-level pass; the frontend-ui skill, if installed, covers accessibility in depth.

Announce the choice in the owner's words, with the reason for each triggered lens and for each lens left out: `Lenses: Spec · Standards · Correctness · Tests · Security (lockfile, src/auth/*) · Performance: not triggered (no queries, no speed targets in the spec) · Accessibility: not triggered (no UI)`. These lenses are diff-level; the deep audits are /secure and /perf, if installed.

## Run the lenses

Brief each lens with [references/lens-brief.md](references/lens-brief.md) and its checklist: [Spec](references/lens-spec.md), [Standards](references/lens-standards.md), [Correctness](references/lens-correctness.md), [Tests](references/lens-tests.md), [Security](references/lens-security.md), [Performance](references/lens-performance.md), [Accessibility](references/lens-accessibility.md). Full mode: every lens in one turn, in parallel, each in a fresh context. Single reviewer: one subagent, every lens of the run, each reported in its own block.

Every brief says, and you keep it so: pointers only; **no word cap** (a cap silently drops findings); discipline skills only (tdd, codebase-design, domain-and-adr, and frontend-ui, browser-testing or observability if installed), no slash commands, no subagents (a subagent that finds this skill again fans out without end); read-only in the shared checkout. There is no overall reviewer above the lenses.

## Verify the findings

Each finding is a hypothesis until its citation checks out. For every finding: the file and line exist at the tip, and the quoted rule, smell hunk or SPEC line exists where it says. A citation that does not resolve moves to "Unverified" in its block and never reaches a fixer. Read the citation, not the reviewer's summary of it. No separate verifier.

## Fix, then review again

Sort the verified findings:
- **Escalation**: the fix changes SPEC (scenario, contract, invariant), an ADR or a §17 domain interface. Ask the owner now, before the fixes start: what is wrong, what it means, the options. "Change the design" → /blueprint is the next step; "leave it" → an accepted risk in the report. Fixes that do not depend on the answer go on.
- **Fix now**: Critical and Required that need no design change, plus dead code that this diff introduced (whatever its label).
- **List only**: Optional, Nit, old dead code, every pre-existing defect. They reach the owner through REVIEW-REPORT.md.

For the fix-now set, with [references/fix-briefs.md](references/fix-briefs.md):
1. A finding that needs a test (a missing test, a green mutation, a bug no test catches) → a **fresh tester** writes it first, one commit of test files only. The coder never edits tests.
2. A **fresh fixer** fixes the rest, commits on top of the tip; structural findings follow [references/simplicity.md](references/simplicity.md) and preserve behaviour exactly. Check mechanically: its commits touch no test file and no §17 interface file, and `check` and build are green. Red that the fixer cannot clear: revert that finding's commit and leave it open.
3. **Repeat review, automatically**, without asking: a **fresh reviewer** who has seen neither the first review nor the fixing gets the fixed findings, the fix commits and the code they touch. Per finding: resolved or not. In the fix diff: anything new.
4. **Decide.** Verify its citations as before. Nothing Critical or Required open → done. Otherwise the open ones are the next fix-now set: steps 1–3 again, with a new fixer and a new reviewer.
5. **Limit: three rounds**, and a finding not resolved twice stops earlier. The scope is always the fixes, never the whole diff again; that is what makes it converge. What is still open is asked at once: fix it another way, change the design, or accept the risk.

## Write REVIEW-REPORT.md

`.scratch/<feature>/REVIEW-REPORT.md`, `Status: final`, from [references/report-template.md](references/report-template.md): the header (base, tip, mode, lenses and triggers), checks, thresholds table, Prove-It (bugfix), one block per lens in its own words with labels inside, fixes, escalations, and the Definition of Done applied item by item. Summary: counts per label per lens and the worst finding of each lens. Never rank across lenses: one lens's clean result must not hide another's Critical.

Post in chat: the summary lines, the owner's decisions, the path to REVIEW-REPORT.md, and `Next: /prove`. Then stop.

## Rationalizations

| Thought | Reality |
|---|---|
| "I built it, I can review it quickly myself" | Same context reviewing itself is confirmation bias. Fresh reviewers, or `/clear` first. |
| "The fixes are small, no need to review them again" | A fix is new code nobody has read. A fresh reviewer, every round. |
| "I'll review the whole diff again to be sure" | That never converges. The repeat review reads the fixes and what they touch. |
| "The design question can wait for the report" | The owner may stop the work with one answer. Ask before the fixes. |
| "Two packages are still blocked, review anyway" | Unbuilt work reads as failure. Exclude it explicitly, or go back to /build. |
| "Keep the lens reports short" | A word cap drops findings without telling you. No cap. |
| "The reviewer says file X line 40" | A claim. Open X:40 and the quoted rule before anything is fixed. |
| "This finding is minor but quick to fix too" | Optional and Nit go to the owner. The fixer touches only fix-now items. |
| "The tests are red but the review can still start" | A red build makes every lens report the same noise. Stop at the gate. |
| "I'll merge the lens findings into one ranked list" | Ranking across lenses lets a passing lens mask a failing one. |

## Red flags

- A requirement inferred from the code or chat when there is no spec.
- A mutation made in the shared checkout.

## Verification

- [ ] Checks run once on the pinned tip, outputs saved under `review/`; Prove-It done for a bugfix.
- [ ] Lenses announced with reasons; each brief has pointers, no word cap, no slash commands, no subagents.
- [ ] Every finding's citation opened; unresolved ones are "Unverified".
- [ ] Every fix round: the fixer's commits touch no test file, `check` green, then a fresh reviewer read the fixes. The last pass is clean, or the owner was asked about what is left.
- [ ] REVIEW-REPORT.md written with per-lens blocks, DoD and thresholds; `Next: /prove` posted.
