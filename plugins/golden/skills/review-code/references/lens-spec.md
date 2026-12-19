# Lens: Spec

Question: **is it the right thing?** A change can follow every standard and still build the wrong thing; this lens checks the diff against what was signed. Quote the SPEC (or DEBUG.md) line for every finding. No spec → report "no spec available" and stop; never infer requirements from the code.

## Sources
- Medium feature: SPEC §1–13 (user stories, acceptance), §17 design and domain interfaces, §18 contracts and migrations, §19 invariants, §20 ADRs, §21 scenarios and the trace matrix, §24 boundaries, §25 rollout; TASKS `Entry:` lines; ADRs.
- Small feature: the mini-spec (user stories with their `Accept:` line, key decisions, out of scope).
- Bugfix: DEBUG.md (confirmed cause, approved fix approach, rollback).
- Packages listed as **not built** are excluded: their scenarios are not "missing".

## Checklist
1. **Missing or partial**: each requirement, acceptance line and scenario in scope has code that does it. Partial = only some cases of it (the happy path but not the §21 error case).
2. **Wrong**: implemented, but the behaviour differs from the SPEC: another value, message, state, order or error than the literal in §21.
3. **Scope creep**: behaviour in the diff that nothing in the SPEC asked for: an extra endpoint, option, flag, field, setting or fallback. Out-of-scope items done anyway.
4. **Scenario → test trace** (S-n): every built scenario maps to at least one test that names it or plainly exercises it, and that test is not skipped. A scenario without a test is a finding; who writes the test is the fix step's business.
5. **Wired**: each slice is reachable from a real entry point, as its `Entry:` line says (route, command, handler, registration), not only from tests. Follow the chain in the code. Code reachable only from tests is a Required finding.
6. **Domain interfaces**: the signatures in the code match §17 (names, parameters, return and error types). Any drift is a design change: flag it with "Design change needed: yes".
7. **Contracts** (§18): API shapes, error format, events, schema as signed; changes additive; idempotency and pagination as specified. Migrations have the signed phases and down path; an irreversible step that §18 does not mark is Critical.
8. **Invariants** (§19): each `I-n` is enforced where §19 says. (Whether a test covers it is the Tests lens.)
9. **ADRs and boundaries**: no decision contradicts an accepted ADR; nothing from §24 "Ask first" or "Never" was done without a logged approval.
10. **Rollout** (§25), if signed: the flag exists with the signed name and default; both states are reachable.
11. **Bugfix**: the fix addresses the confirmed cause, not the symptom; it follows the approved approach; it is **minimal**: no change beyond what the cause needs (refactors, renames, unrelated cleanups are findings).

## Labels
Missing core behaviour, a wrong literal on a core path, an unmarked irreversible step: Critical. Partial, unwired, untraced scenario, contract drift, scope creep: Required. A gap whose fix needs a SPEC, ADR or interface change: mark "Design change needed: yes"; the orchestrator escalates it.
