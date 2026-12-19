# PR body template

Write `.scratch/<x>/PR.md` in the repo's language (its recent PRs and commits; else the owner's). Start at the first heading, no preamble. Sections in this order; one that does not apply stays as one line, `None: <reason>` (no contract change, no flag). Keep prose short: colleagues have the diff open, the body shows them its shape, how it was proved and what could break.

If the repo has a PR template, fill that instead and put these sections under its headings (the summary visual under its description, Evidence under its testing section, Merge danger under its risk section); keep its checkboxes and tick only what you proved.

```markdown
## What and why
<2–3 sentences of business context: who needs it, what changes for them, why now. No links to user stories or internal docs.>

## Summary
<one visual, rarely two, each next to the line it supports (see "Summary visuals")>

## Contracts and migrations
- <API / event / schema change → compatible | breaking for <consumer>, what they must do>
- <migration <file>: what it does · reversible: down path <file> | not reversible: <why>>

## Merge danger
**Door:** one-way | two-way — <why, in one line>
**Blast radius:** <one word> — <who or what breaks if this is wrong>

## Flag and rollback
- Flag: `<name>`, default <off>, both states tested (<test files>), removal <date>
- Rollback: <flag off | revert> · data written by the new code: <what happens to it> · migration: <down path | none>

## How to verify
**Evidence**
- `<test name>` (<file>): fails before (<sha>: <one-line failure>) → passes now
- Thresholds: <metric> <before> → <after> (<command>)
**Run:** `<check>` · `<build>`
**By hand:**
1. `<step>` → `<expected>`
2. Must fail: `<step>` → `<expected error>`

## Decisions
- [ADR-NNNN: <title>](docs/adr/NNNN-<slug>.md)

## Risks
- <accepted risk that a colleague could trip over: what, when, mitigation>

<Cleanup line, only if the owner approved a debris removal: "Removed after acceptance: <what>, with the owner's approval.">
```

## Per mode

**Feature** (SPEC + ACCEPTANCE.md):
- What and why: SPEC §1 Intent, §2 Problem.
- Summary: the diff, shaped by SPEC §17.
- Contracts and migrations: SPEC §18 and the migration files in the diff.
- Merge danger: SPEC §25–26, the migrations, the escalations in TASKS and ACCEPTANCE §2.
- Flag and rollback: SPEC §25, as proved in ACCEPTANCE §7.
- Evidence: the scenario and invariant tests from ACCEPTANCE §3–4 (the red sha is the tester commit in the build log); thresholds from ACCEPTANCE §8 and, if /perf ran, PERF.md "before → after"; by-hand steps from ACCEPTANCE §6.
- Decisions: ADRs added or replaced in the diff.
- Risks: ACCEPTANCE §9 accepted risks and SPEC §26, only those a colleague merging, deploying or building on this could hit.

**Bugfix** (DEBUG.md + ACCEPTANCE.md). Replace "What and why" with:

```markdown
## Bug
<the user's symptom, who saw it, in 1–2 sentences>

## Cause
<the confirmed cause and the proof that confirmed it; one line on the hypotheses ruled out if that helps a reviewer>

## Fix
<the minimal change, why at this place; the alternative not taken, if a reviewer would ask>
```

Summary: a diff sketch of the faulty path is usually enough. Evidence: the regression test red at the sha in DEBUG.md with the user's symptom, green now. Rollback: from DEBUG.md. Contracts, flag, decisions: `None` unless the fix touches them.

**Small feature** (mini-spec + ACCEPTANCE.md): What and why from the mini-spec; Evidence one line per `Accept:` line → test; rollback is the revert plus any migration's down path; flag and decisions usually `None`.

## Summary visuals

Pick the **smallest view that makes the point**. Keep only the calls, files, props, states and boundaries the reader needs; use the repo's domain words (`GLOSSARY.md`).

- **Pseudocode**: logic or an algorithm.
  ```text
  on(apply coupon)
    if coupon already used for order → reject "Coupon used"
    total = total × (1 − rate)
  ```
- **Call tree**: runtime control flow.
  ```text
  POST /coupons
    applyCoupon
      couponRepo.find
      order.applyDiscount
  ```
- **Component tree**: UI structure, with the state and module boundaries that matter.
  ```text
  <CheckoutPage> (src/routes/checkout.tsx)
    useCart()
    <CouponField> (packages/ui)
  ```
- **File tree**: file responsibilities or a broad refactor, shallow.
  ```text
  src/
  ├── domain/coupon.ts     # rules and invariants
  └── adapters/http/       # POST /coupons
  ```
- **Mermaid** (sequence or flow): interaction or data flow between parts. GitHub and GitLab render it; it reads as raw text in a terminal.
- **Diff sketch**: what changes when the surrounding shape already exists. Match its shape to the topic (component tree, file tree, call tree, control flow):
  ```diff
   applyCoupon
     couponRepo.find
  +  ensureNotUsed(order)
     order.applyDiscount
  ```
- **The whole block**: only when most of it is new, or omitted context would hide order or ownership.

Place each visual next to the short text it supports. One is the norm, several are rare, all of them is a wall.

---
Summary visuals, Evidence (before → after) and Merge danger (door + blast radius) follow Matt Pocock's `pr` skill, which credits Dex Horthy's `show-me` skill (Humanlayer).
