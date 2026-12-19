# /review-code

> Package: `golden`  ·  Invocation: owner command

A review in the session that wrote the code is confirmation bias. /review-code hands the finished diff to fresh reviewers, one per lens, checks their citations, runs one round of fixes and writes `.scratch/<feature>/REVIEW-REPORT.md`. It runs on every path after the build step (after /build on the small and medium paths, after /fix on the bug path) and before /prove.

## When to use

- /build has finished: every package is `done`, `blocked` or `waiting`.
- /fix has turned the frozen regression test green.
- A small feature built in one session needs a fresh reviewer.
- Acceptance remarks were fixed and the new commits need a delta review before /prove runs again.

**Not for:** cleaning up working code without a spec (/tidy); deep security or performance audits (/secure, /perf from `golden-audit`); acceptance against what the owner approved (/prove); an unfinished or red build (back to /build or /fix).

## How it works

1. **Mode.** Full (TASKS.md with design packages): one fresh subagent per lens, in parallel. Single reviewer (small feature or bugfix): one fresh subagent carries every lens. No subagents: if this session wrote the code, the owner runs `/clear` first; then the lenses run one at a time, each written to a draft report before the next.
2. **Entry gate.** Clean tree and a finished build; blocked and waiting packages are reviewed as excluded, not missing. `check`, build and the slow commands run once, with outputs saved under `.scratch/<feature>/review/`; red stops the review. Thresholds from the SPEC are run or marked `not measured`. For a bugfix, a mechanical Prove-It check: the regression test is unchanged, red at the red sha and green at HEAD.
3. **Lenses.** Always Spec, Standards, Correctness and Tests. Security, Performance and Accessibility only when the diff or SPEC triggers them. Each choice is announced with its reason.
4. **Verify.** Every finding is a hypothesis until its `file:line` and quoted rule or SPEC line are opened at the tip. Citations that do not resolve go under "Unverified" and are not fixed.
5. **One fix round.** A finding that would change the SPEC, an ADR or an approved domain interface becomes an escalation for the owner. Critical and Required findings, plus dead code this diff introduced, are fixed: a fresh tester writes any missing test first, a fresh fixer changes code without touching tests, and a fresh re-checker looks only at the fixed items. Then it stops; there is no second round.
6. **Report.** REVIEW-REPORT.md has one block per lens with Critical/Required/Optional/Nit labels inside it, no ranking across lenses, and the Definition of Done item by item. Next: /prove.

## Inputs and outputs

| Reads | Writes |
|---|---|
| `.scratch/<feature>/SPEC.md`, `TASKS.md` or `DEBUG.md` | `.scratch/<feature>/REVIEW-REPORT.md` (`Status: final`) |
| The diff against the base, git log | `.scratch/<feature>/review/*.txt` (check and threshold outputs) |
| `CODING_STANDARDS.md`, root `REVIEW.md`, `CLAUDE.md`/`AGENTS.md`, `GLOSSARY.md`, ADRs | Fix commits on the build branch (tester, then fixer) |
| Project `check`, build and slow commands | An older report renamed `REVIEW-REPORT-<n>.md` on a delta review |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `code-review` | Spec and Standards axes; the Fowler smell baseline (the repo overrides it, smells are judgement calls); a fresh subagent per axis; a citation per finding; reports side by side, never ranked |
| Matt Pocock | `code-review` (docs, changesets) | No word cap; no recursive invocation; findings are hypotheses until checked; reviews do not converge |
| Matt Pocock | `implement-spec` | Fix all findings in one fresh agent after the review |
| Addy Osmani | `code-review-and-quality` | Correctness and Tests lenses; Critical/Required/Optional/Nit labels; self-check against callers, guards and tests; pre-existing defects kept apart; zero findings is valid |
| Addy Osmani | `code-simplification` | Behaviour-preserving structural fixes (`references/simplicity.md`) |
| Addy Osmani | `agents/*` (security, performance, accessibility, test, code reviewer) | Checklists for the triggered lenses; unmeasured values marked `not measured` (from `web-performance-auditor`) |
| Addy Osmani | `references/definition-of-done.md` | The Definition of Done applied item by item |

**Changed or left out:**
- One fresh reviewer per lens rather than Addy's single five-axis review, and no overall reviewer on top: each lens gets a narrow, clean context.
- One fix round instead of fixing until every Critical is closed: reviews do not converge, and what is left goes to Gate 2.
- No multi-model review (Addy): it breaks portability.
- Dead code this diff introduced is deleted without asking; old dead code is only listed.
- The report stays internal and is not commented on the PR, unlike `implement-spec`.

## See also

- /build — produces the diff this skill reviews.
- /fix — the bug path's build step; a red bugfix goes back there.
- /prove — next step; collects open findings from REVIEW-REPORT.md.
- /tidy — manual behaviour-preserving cleanup, outside the review.
- /retro — turns recurring findings into checks or standards.
