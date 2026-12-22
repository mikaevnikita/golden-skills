# ACCEPTANCE.md template

Write `.scratch/<feature>/ACCEPTANCE.md` in the owner's language. Keep the blocks in this order: the owner reads top-down and should be able to stop after the verdict. Every row names its evidence. Words come first everywhere; an ID follows them, in brackets or after `·`, and never stands alone. A block that does not apply keeps its heading with one line, `N/A (<reason>)`, the reason taken from the SPEC (`Not needed: …`), the mini-spec or DEBUG.md.

```markdown
# ACCEPTANCE: <feature>

Status: awaiting owner | accepted <YYYY-MM-DD> · Date: <YYYY-MM-DD> · Mode: full | short (bugfix) | short (small feature)
Risk: standard | elevated (risky path <path> touched; CLAUDE.md) | risky paths: not declared in CLAUDE.md
Base: <ref>@<sha> · Tip: <sha> · Review: REVIEW-REPORT.md (tip after fixes <sha>) · Previous: ACCEPTANCE-<n>.md | none

## 1. Verdict
**READY** | **NOT READY**
- <what is wrong → what it means, one line per blocker> (R-n) | <READY: what was proved, in one line>

## 2. Deviations from SPEC and escalations
- Changed with your answer: <what changed and why> (Q-n)
- Not as approved: <what differs → what it means> · file:line · SPEC line (R-n)
- Not built: <what does not work yet, and the question it waits for> (Pn, Q-n)
- Questions still open: <the question in words> (Q-n)
<or: none>

## 3. Invariants → tests
| Rule | Test | Result | ID |
|---|---|---|---|
| Balance never negative | tests/wallet.prop.test.ts:12 `balance_never_negative` (property) | ✓ | I-1 |
| Coupon used once per order | — | **✗ NO TEST** | I-2 · R-1 |

## 4. Scenarios → tests
| Scenario | Test (file:name) | Result | ID |
|---|---|---|---|
| Valid coupon → total 90.00 | tests/coupons.int.test.ts:30 `applies_10_percent` | ✓ pass, literal 90.00 asserted | S-1 |
| Expired coupon → "Coupon expired" | tests/coupons.int.test.ts:58 | ✗ fail | S-4 · R-2 |
Small feature: one row per US `Accept:` line.

## 5. Where to look
- Contracts: <openapi.yaml: POST /coupons, new 409 error>
- Migrations: <db/migrations/0042_coupons.sql: new table, down path present>
- Domain: <src/domain/coupon.ts: Coupon, applyCoupon(); "once per order" enforced in redeem()>
- ADRs: <docs/adr/0007-…md>
- Glossary: <GLOSSARY.md diff: terms added, changed, removed>

## 6. How to try by hand
Walked by the agent at <sha>, <date>; outputs in prove/walk/.
Start: `<launch command>`
1. `<action>` → expected `<literal>` → got `<output>` ✓
2. …
Must fail: `<action>` → expected `<error>` → got `<output>` ✓
<or: not walked: <why> · R-n>

## 7. Release readiness
Only what SPEC §25 approved.
| Item | Approved | Evidence | Result |
|---|---|---|---|
| Flag `coupons_v2` | yes, default off | src/flags.ts:14; tests on/off: tests/coupons.flag.test.ts:8, :22 | ✓ |
| Rollback | yes: flag off, then revert | flag off = old path (test :22); revert clean | ✓ |
| Migration 0042 | yes, reversible | up → down → up: prove/migrate.txt | ✓ |
| Alert "coupon failures" | yes | — | ✗ rule not in repo · R-3 |
| Load test | Not needed: internal, ~20 users | — | N/A |

## 8. Thresholds
| Metric | Number | Fact | Command |
|---|---|---|---|
| Changed-line coverage | ≥ 80% | 86% | `<cmd>` (prove/coverage.txt) |
| p95 POST /coupons | < 200 ms | 240 ms (5 runs, median) | `<cmd>` · R-4 |
Not measured:
- <metric> — <why: no command / needs staging>

## 9. Open
- Review findings not fixed (REVIEW-REPORT.md): <what is wrong → what it means · label> (ID) | none
- Audits: security/perf audit not run (neither report present; a remark only if a risky path in CLAUDE.md requires it) — or one line each:
- /secure: SECURITY.md missing | stale (sha <x>, code changed since) | open Critical <n> | open High <n> | ok — <highlight: why it matters here> (R-n)
- /perf: PERF.md <same>
- Accepted risks: <risk · from SPEC §26 or the owner's words, date>

## 10. Owner confirms
Cannot be checked from the repo:
- [ ] <the flag exists in the flag service with default off>
- [ ] <the alert routes to on-call>
- [ ] <production env var X is set>

## Owner's decision
<written after the answer>
Fix: <what, in words> (R-1, R-3) → TASKS.md P<n> — next: /build | /fix
Escalations: <what, in words> (R-n) → /blueprint | /diagnose
Risks accepted: <what, in words; the owner's words if any> (R-n)
<or: accepted <date>>
```

## Short mode

- **Bugfix**: block 3 becomes **Cause → regression test**: the confirmed cause (DEBUG.md), the regression test `file:name`, red at `<sha>` with the user's symptom, green at the tip, unchanged since (from REVIEW-REPORT Prove-It, re-confirmed by the checker). Block 4: the original repro → the regression test. Block 6: the original repro, walked; the must-fail step is the repro on the old symptom's input. Block 7: the rollback from DEBUG.md only. Blocks 5 and 8: `N/A` unless the fix touches a contract or a migration, or DEBUG.md is a performance bug.
- **Small feature**: block 3 `N/A (mini-spec names no invariants)` unless it does. Block 4: one row per US `Accept:` line. Block 7: rollback (revert, plus any migration's down path).
- **Elevated**: every block in full form. A release item no approved document covers goes to block 10, never invented.

## Chat summary

Remarks by what is wrong and what it means, not by ID.

```
ACCEPT <feature> · tip <sha> · mode full · risk standard
NOT READY
- <what is wrong> → <what it means for users, money, data>   (each blocking remark)
Rules proved by a test 4/5 · scenarios 11/12 · walked by hand ✓ (the forbidden step was refused ✓) · release 3/4 · thresholds 2 ok, 1 over, 1 not measured
Not blocking: <remarks in words> · review leftovers: 3 minor · security audit not run (payments are touched) · performance audit ok
Only you can confirm: <items>
.scratch/<feature>/ACCEPTANCE.md
```

Then the question: accept, or which remarks to fix.
