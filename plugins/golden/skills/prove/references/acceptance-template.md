# ACCEPTANCE.md template

Write `.scratch/<feature>/ACCEPTANCE.md` in the owner's language. Keep the blocks in this order: the owner reads top-down and should be able to stop after the verdict. Every row names its evidence. A block that does not apply keeps its heading with one line, `N/A (<reason>)`, the reason taken from the SPEC (`Not needed: …`), the mini-spec or DEBUG.md.

```markdown
# ACCEPTANCE: <feature>

Status: awaiting owner | accepted <YYYY-MM-DD> · Date: <YYYY-MM-DD> · Mode: full | short (bugfix) | short (small feature)
Risk: standard | elevated (risky path <path> touched; CLAUDE.md) | risky paths: not declared in CLAUDE.md
Base: <ref>@<sha> · Tip: <sha> · Review: REVIEW-REPORT.md (tip after fixes <sha>) · Previous: ACCEPTANCE-<n>.md | none

## 1. Verdict
**READY** | **NOT READY**
- <why, one line per blocker, with its R-n and block> | <READY: what was proved, in one line>

## 2. Deviations from SPEC and escalations
- Changed with the owner's answer: <Q-n: what changed, §13 line>
- Not as approved: <R-n · what differs · file:line · SPEC line>
- Not built: <packages / scenarios, blocked: Q-n>
- Open escalations: <E-n / Q-n, still unanswered>
<or: none>

## 3. Invariants → tests
| I-n | Rule | Test | Result |
|---|---|---|---|
| I-1 | Balance never negative | tests/wallet.prop.test.ts:12 `balance_never_negative` (property) | ✓ |
| I-2 | Coupon used once per order | — | **✗ NO TEST** · R-1 |

## 4. Scenarios → tests
| S-n | Scenario | Test (file:name) | Result |
|---|---|---|---|
| S-1 | Valid coupon → total 90.00 | tests/coupons.int.test.ts:30 `applies_10_percent` | ✓ pass, literal 90.00 asserted |
| S-4 | Expired coupon → "Coupon expired" | tests/coupons.int.test.ts:58 | ✗ fail · R-2 |
Small feature: one row per US `Accept:` line.

## 5. Where to look
- Contracts: <openapi.yaml: POST /coupons, new 409 error>
- Migrations: <db/migrations/0042_coupons.sql: new table, down path present>
- Domain: <src/domain/coupon.ts: Coupon, applyCoupon(); I-2 enforced in redeem()>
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
| Flag `coupons_v2` | §25, default off | src/flags.ts:14; tests on/off: tests/coupons.flag.test.ts:8, :22 | ✓ |
| Rollback | §25: flag off, then revert | flag off = old path (test :22); revert clean | ✓ |
| Migration 0042 | §18, reversible | up → down → up: prove/migrate.txt | ✓ |
| Alert "coupon failures" | §25 | — | ✗ rule not in repo · R-3 |
| Load test | Not needed: internal, ~20 users | — | N/A |

## 8. Thresholds
| Metric | Number | Fact | Command |
|---|---|---|---|
| Changed-line coverage | ≥ 80% | 86% | `<cmd>` (prove/coverage.txt) |
| p95 POST /coupons | < 200 ms | 240 ms (5 runs, median) | `<cmd>` · R-4 |
Not measured:
- <metric> — <why: no command / needs staging>

## 9. Open
- Review findings not fixed (REVIEW-REPORT.md): <ID · label · one line> | none
- Audits: security/perf audit not run (neither report present; a remark only if a risky path in CLAUDE.md requires it) — or one line each:
- /secure: SECURITY.md missing | stale (sha <x>, code changed since) | open Critical <n> | open High <n> | ok — <highlight: R-n, why it matters here>
- /perf: PERF.md <same>
- Accepted risks: <risk · from SPEC §26 or the owner's words, date>

## 10. Owner confirms
Cannot be checked from the repo:
- [ ] <the flag exists in the flag service with default off>
- [ ] <the alert routes to on-call>
- [ ] <production env var X is set>

## Owner's decision
<written after the answer>
Fix: R-1, R-3 → TASKS.md P<n> — next: /build | /fix
Escalations: <R-n → /blueprint | /diagnose>
Risks accepted: <R-n, the owner's words if any>
<or: accepted <date>>
```

## Short mode

- **Bugfix**: block 3 becomes **Cause → regression test**: the confirmed cause (DEBUG.md), the regression test `file:name`, red at `<sha>` with the user's symptom, green at the tip, unchanged since (from REVIEW-REPORT Prove-It, re-confirmed by the checker). Block 4: the original repro → the regression test. Block 6: the original repro, walked; the must-fail step is the repro on the old symptom's input. Block 7: the rollback from DEBUG.md only. Blocks 5 and 8: `N/A` unless the fix touches a contract or a migration, or DEBUG.md is a performance bug.
- **Small feature**: block 3 `N/A (mini-spec names no invariants)` unless it does. Block 4: one row per US `Accept:` line. Block 7: rollback (revert, plus any migration's down path).
- **Elevated**: every block in full form. A release item no approved document covers goes to block 10, never invented.

## Chat summary

```
ACCEPT <feature> · tip <sha> · mode full · risk standard
NOT READY — R-1 I-2 has no test · R-2 S-4 fails · R-4 p95 240 ms > 200 ms
Invariants 4/5 · scenarios 11/12 · walk ✓ (must-fail ✓) · release 3/4 · thresholds 2 ok, 1 over, 1 not measured
Open: review 3 (Optional 2, Nit 1) · /secure: missing, highlighted (§24 payments) · /perf: ok
Owner confirms: 3 items
Remarks: R-1 … · R-2 … · R-3 … · R-4 …
.scratch/<feature>/ACCEPTANCE.md
Which remarks to fix? Or accept.
```
