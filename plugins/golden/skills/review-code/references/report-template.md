# REVIEW-REPORT.md template

Write `.scratch/<feature>/REVIEW-REPORT.md` in the owner's language, keeping these headings: /prove reads them. Its existence is the signal for /prove; nothing is written to TASKS.md and nothing goes into a PR.

Give each verified finding an ID by lens: `SPEC-n`, `STD-n`, `COR-n`, `TST-n`, `SEC-n`, `PERF-n`, `A11Y-n`; orchestrator findings from checks, thresholds and Prove-It are `CHK-n`.

```markdown
# REVIEW: <feature>

Status: draft | final · Date: <YYYY-MM-DD> · Mode: full | single reviewer | no subagents · Base: <ref>@<sha> · Tip reviewed: <sha> · Tip after fixes: <sha>
Lenses: Spec · Standards · Correctness · Tests · <triggered, with the trigger> · <left out, with why>
Not built (excluded): <packages and scenarios, blocked: Q-n> | none
Previous review: REVIEW-REPORT-<n>.md (delta from <sha>) | none

## Summary
| Lens | Critical | Required | Optional | Nit | Fixed | Open | Worst finding |
|---|---|---|---|---|---|---|---|
| Spec | 0 | 1 | 0 | 0 | 1 | 0 | SPEC-1 S-4 not wired to POST /coupons |
| … | | | | | | | |
Escalations: <n> · Unverified: <n> · Pre-existing listed: <n>
(No ranking across lenses and no overall verdict: /prove gives the verdict.)

## Checks
| Command | Result | Output |
|---|---|---|
| `check` | ✓ 412 passed, 0 skipped | review/check.txt |
| build | ✓ | review/build.txt |

## Thresholds (SPEC §23)
| Metric | Number | Measured | Command | Status |
|---|---|---|---|---|
| Changed-line coverage | ≥ 80% | 86% | `<cmd>` | ok |
| p95 POST /coupons | < 200 ms | — | — | not measured: needs a staging load |
A failed row is a `CHK-n` Required finding.

## Prove-It (bugfix only)
Test <file:name> unchanged since <sha> ✓ · red at <sha>: <symptom line> ✓ · green at tip ✓ · fix minimal: see Spec block

## Spec
<the lens block as reported, lightly cleaned: findings with ID, label, file:line, source, fix, judgement call; then Pre-existing; then Not checked; then Unverified>

## Standards
## Correctness
## Tests
## Security | Performance | Accessibility   (only the lenses that ran)

## Fixes
| Round | ID | Label | Tester | Fixer | Repeat review |
|---|---|---|---|---|---|
| 1 | TST-1 | Required | a1b2c3d (red→green) | — | RESOLVED |
| 1 | COR-2 | Critical | b2c3d4e | c3d4e5f | RESOLVED; new: COR-4 Required |
| 1 | STD-3 | Required | — | NOT FIXED: check red, reverted | open |
| 2 | COR-4 | Required | — | d4e5f6a | RESOLVED |
Last pass: clean | stopped after round 3, open: <IDs>
`check` and build after fixes: ✓ · fix commits: <range>

## Escalations
**E1 — <ID>: <title>**: <what the fix would change in SPEC/ADR/interface, the evidence, the options, the recommendation and why>
Owner's answer: <their words, date> | not answered yet

## Open for the owner
<every finding not fixed: Optional, Nit, NOT FIXED, OBJECTION with its evidence, NOT RESOLVED after the last round; one line each, by lens>

## Pre-existing (not fixed)
<defects and dead code already at the base, by lens>

## Definition of Done
<the checklist below, each item ✓ | ✗ | n/a with its evidence>
```

## Definition of Done, applied mechanically

Each item gets ✓, ✗ or `n/a (why)` and the evidence that decided it: a command output, a lens block, a finding ID. Never tick an item from impression. An item whose evidence is missing is ✗ with "no evidence".

**Correctness**
- [ ] All acceptance criteria met: Spec block has no open missing/partial/wrong finding for built scope.
- [ ] Behaves as intended at runtime, not only compiled: build ✓, and the `Entry:` chains were followed (Spec, wiring).
- [ ] New behaviour covered by tests that fail without the change: Tests block (mutation probe, S-n trace); bugfix: Prove-It.
- [ ] No regressions: `check` green after fixes, 0 skipped.
- [ ] Edge cases and error paths handled: Correctness block has no open Critical/Required.

**Quality**
- [ ] Intent-revealing names and structure: Standards block (Mysterious Name, structure findings).
- [ ] No duplicated business logic: Standards block (Duplicated Code).
- [ ] No dead code, debug output or commented-out blocks introduced: Standards block, dead code list.
- [ ] Scoped to the task, no unrelated refactors: Spec block (scope creep).
- [ ] Lint and format pass: `check` output.

**Integration**
- [ ] Works with the rest of the system: `check` and build on the tip; Correctness (callers).
- [ ] Migrations, config and feature flags accounted for: Spec block against SPEC §18, §25 (or n/a).
- [ ] Backward compatibility of public interfaces and APIs: Spec block, contracts (§18).

**Documentation**
- [ ] Public interfaces, APIs and user-facing behaviour documented: updated OpenAPI/ER or docs in the diff (or n/a).
- [ ] Decisions worth keeping recorded as ADRs: ADR files in the diff or `docs/adr/` for the decisions SPEC §20 marks (or n/a).
- [ ] Docs describe the current state in timeless language: no "now", "new", "changed from" in the diff's docs.

Ship-readiness (rollout, monitoring, rollback, the owner's approval) belongs to /prove.

## Chat summary

Findings by what goes wrong, not by ID.

```
REVIEW <feature> · tip <sha> · lenses: Spec, Standards, Correctness, Tests, Security
Critical 1 · Required 4 · Optional 5 · Nit 1
Worst found: <per lens with a finding: what went wrong → what it would have meant> — fixed | open
Fixed 5 in 2 rounds · last repeat review: clean · open 6, all minor
Your decisions: <the question in words → the answer> | none
Thresholds: 2 ok, 1 not measured (<which, why>)
.scratch/<feature>/REVIEW-REPORT.md
Next: /prove
```
