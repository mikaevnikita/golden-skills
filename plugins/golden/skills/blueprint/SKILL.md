---
name: blueprint
description: Turn an interviewed SPEC into a technical design (the technical part of .scratch/<feature>/SPEC.md, §14–27), a slicing plan in TASKS.md and draft ADRs, then hold Gate 1 with the owner. Run it after /shape (full mode) and before /build.
disable-model-invocation: true
---

# Design

Decide **how** the interviewed feature gets built, write it down so fresh agents can build it without you, and put on one page only what the owner must sign. The owner signs **meaning and irreversibility**: scenarios, invariants, contracts, domain interfaces, migrations, stack and lock-in, scope. Everything else (modules inside the boundary, packages, waves, file zones, test pyramid, seam details) is your call: make it, write it down, and say plainly what you guessed.

This needs a live owner. In a non-interactive run, report that the design is waiting for its owner and stop.

Every question, gate and summary goes to the owner by [references/ask-owner.md](references/ask-owner.md): through the question tool, in plain language, without internal codes.

## Start

0. **Models**: use `.scratch/<feature>/MODELS.md`, or ask once ([references/models.md](references/models.md)). This command is the role "Interview, design".

1. Read `.scratch/<feature>/SPEC.md`. Expect `Status: interviewed`; anything else (draft, missing) → tell the owner the next step is /shape, and stop. If §14–27 already exist, resume: §13 holds what is decided, §27 what is assumed, the open spikes say where you stopped.
2. Read `GLOSSARY.md`, the ADRs (`docs/adr/` or the repo's own place), `AGENTS.md`/`CLAUDE.md`, `CODING_STANDARDS.md` if present, `docs/capability-map.md` if present (its constraints bind you; this epic's module id is its scope and the modules it depends on are its boundary; its `For /blueprint` items about this module are your questions), and the code in the area.
3. If `.scratch/<feature>/TASKS.md` exists with packages not `done`: the same feature being redesigned → update it in place; anything else → stop and ask. Unfinished packages may be mid-build in another session.
4. **Facts before questions.** Establish yourself, and write into §15–16 as you go:
   - greenfield or brownfield; stack, versions, and the commands for build, test, lint, typecheck;
   - whether an aggregate `check` command exists and passes on the base commit (run it);
   - the program's entry points the feature will hang off (CLI, route, screen, event handler);
   - existing seams and prior-art tests near the change; untracked fixtures the tests need.
   Report what you found in a few lines. Ask the owner only what the environment cannot tell you.

## Needs check

One short round before any design work, so you spend effort only where the feature needs it. For each item give yes/no and the reason, in chat:

```
What this feature needs (my recommendation):
1. Load tests — no: internal admin screen, ~20 users
2. Monitoring (metrics) — yes: new payment path, need to see failure rate
3. Healthcheck — yes: new service, the orchestrator must know it is alive and ready
4. Alerts — yes: on the failure-rate metric only
5. Rollback plan — yes: there is a DB migration
6. Feature flag — yes: lets us ship dark and kill it in a minute
7. Sensitive area (auth, PII, payments, external input, LLM) — yes: card data passes through
```

Then one question: take this list, or change some of it. The question names what is in and what is out.

An approved item is worked out in its section. A declined one becomes a single line in that section, `Not needed: <reason>`, so /prove (and /secure, if installed) see a deliberate refusal rather than a gap. Log the answers in §13.

## Rounds

Technical questions go in **rounds** by **frontier**, exactly as in an interview: at most 4 questions in one call of the question tool, each with options, a recommendation and its reason (evidence from the code, docs or the SPEC); a question that depends on another open one waits for a later round.

- Ask the owner only what is theirs: what changes meaning, cost or reversibility (stack and lock-in, contracts other people consume, data that cannot come back, a seam choice that decides what the tests can catch). Decide the rest yourself and list it under "what I guessed" in §14.
- **Seams**: propose the highest seam that tests the behaviour, prefer existing ones, as few as possible, ideally one. Confirm the choice in a round before you build the test strategy on it; the details stay yours.
- A non-blocking unknown becomes an assumption in §27 (`(agent's assumption)`, with how it would be checked), not a question.
- **Spikes.** A research spike (docs, library limits, "is X possible") you run now, with a fresh subagent if available, and record the finding. A spike that needs code becomes a W0 package with a timebox; its result reaches the owner as a question that blocks only the packages that depend on it, everything else goes on.
- Every confirmed answer: write it into its section and append it to §13 marked `(design)`. A new domain term goes into `GLOSSARY.md` as soon as the owner confirms it.

## Write the technical part

Append §14–27 to the same SPEC using [references/spec-tech-template.md](references/spec-tech-template.md), filling sections as rounds settle them. Rules that shape the content:

- **Domain interfaces as code.** Domain types, use cases and ports go into §17 as real signatures in the project's language: invariants, errors and ordering included, bodies omitted. They are what /build materializes first and what the tests are written against, so they freeze at Gate 1. The domain and use cases reach infrastructure (database, network, queues, files, clock, third-party APIs) **only through ports**, even when there is one implementation today: any infrastructure can be swapped without touching the domain. Inside the domain, no interfaces over in-process code with a single implementation. Brownfield: follow the existing architecture, do not impose layers.
- **Contracts first**: API, schema/ER, events, error format, idempotency, compatibility (§18). Change by addition; whatever is observable will be depended on.
- **Every threshold is a number, a reason and a command** (§23). A number without a command is a wish. Offer the defaults in the template when the owner named none.
- When the interface shape is genuinely contested, run [references/design-it-twice.md](references/design-it-twice.md). Skip it when one shape is obviously right.
- Any schema change, data migration or removal of old code: read [references/migrations.md](references/migrations.md) before writing §18 and the slicing.
- **ADR drafts.** For every decision that is hard to reverse, surprising without context **and** a real choice between alternatives (the owner's §11 candidates included), write a short draft in `.scratch/<feature>/adr/` in the repo's ADR convention (default `NNNN-slug.md`); one that contradicts an existing ADR says "Contradicts ADR-N, because…", and the old one is deleted when the new one lands.

## Slice

Write `.scratch/<feature>/TASKS.md` from [references/tasks-template.md](references/tasks-template.md). Slicing is entirely yours: the owner sees one line per slice at the gate, never the packages.

- **Tracer bullets**: each slice is a narrow path through every layer it needs, demoable on its own. Name it by what you will show when it is done.
- **Wired**: every slice is reachable from a program entry point, not only from tests. Each package carries `Entry: <entry point> → … → <what is built>`. A package that wires nothing is allowed only if it names the slice that will wire it.
- **W0 first**: missing or broken `check` (lint + typecheck + tests + architectural imports + domain coverage), characterization tests for brownfield code you will touch, prefactoring ("make the change easy, then make the easy change"), code spikes. Greenfield: the first slice is a **walking skeleton** (the thinnest end-to-end path through all layers) with a working `check`; it is mandatory, and there is no separate slice 0.
- **Critical pieces** (money, access, data that cannot come back, hard logic) get a package of their own with a stronger model: "Critical pieces" in [references/models.md](references/models.md).
- Packages, file zones, waves, sizing and the self-quiz are in the template. Riskiest work goes early.

## Check the design

Before the owner sees the approval page, in this order:
1. **Compile the interfaces** from §17 in a throwaway worktree: [references/compile-interfaces.md](references/compile-interfaces.md). Errors in them are fixed now.
2. **Fresh design review**: one fresh subagent reads the SPEC and TASKS and looks for what will go wrong, by [references/design-review.md](references/design-review.md). Check its evidence, fix what is yours, ask the owner at once about what is theirs, and send a changed design to a fresh reviewer again.
3. Write the risks that held into §26, each with its consequence. Every one of them is on the approval page.

## Gate 1

Put §14 at the top of the technical part, and post the same page in chat, in plain words and without codes. One page, in this order:

1. **What I guessed / where I'm unsure** (the decisions you made for the owner, the weakest assumptions)
2. **Risks** the fresh reviewer found: what can go wrong → what it means for the owner or their users; open ones first, then those already fixed
3. Scenarios and acceptance criteria (one line each)
4. Domain invariants, as an explicit list (each later becomes "invariant → test" at acceptance)
5. Contracts (API, schema, events, error format)
6. Domain interfaces (they freeze here), with the compile result: compiled, or not and why
7. **Migrations and the irreversible**, as a separate block
8. Stack and lock-in, with the decisions that will be recorded: `<decision>, because <why>; instead of <alternative>`
9. Out of scope
10. Slices, one line each: "what I will show when it is done"; a critical one also says which stronger model builds it and why

Then ask for approval through the question tool: approve, change something, or stop. Only an explicit approval counts: that option, or "ок", "yes", "да". "Whatever you think" is delegation: ask again with two concrete options. "Sounds good" may be a polite exit: ask what they would change. A correction is folded in, what it touched is checked again (compile, fresh review), and the page is posted again.

On "ок":
1. Set `Status: approved <date>` in SPEC and TASKS.
2. Move the ADR drafts to `docs/adr/` (deleting any ADR they supersede), and post one line per ADR: `Decision recorded: <decision>, because <why>; instead of <alternative> (<file path>)`.
3. **Terminal turn.** Tell the owner the next step is /build, which they start. Do not write production code or tests, and leave no stubs in the repo.

A hand edit of SPEC or TASKS after approval drops the status back to `draft` until the owner re-approves. Status fields and the build log that /build writes do not count as edits.

## Rationalizations

| Thought | Reality |
|---|---|
| "I'll just ask the owner which library" | Facts and technical choices are yours. Decide, give the reason, list it under "what I guessed". |
| "The owner should approve the packages too" | Their attention belongs to meaning and irreversibility. Slicing mistakes surface as escalations in /build. |
| "The interfaces can settle during /build" | Tests are written against them before code exists. Unfrozen interfaces mean tests by imagination. |
| "The interfaces are obviously valid" | A generic, an import cycle or a wrong return type shows only in the compiler. Minutes now, a wave later. |
| "I wrote the design, I can check it" | You will confirm your own assumptions. A fresh agent reads it. |
| "This risk is small, no need to bother the owner" | One line with its consequence. They decide what is small. |
| "This module is done once its tests pass" | Unwired code is not a feature. Every slice needs its `Entry:` line. |
| "Coverage should be high" | Give the number, the reason and the command, or it is a wish. |
| "The rename is one line" | Old and new code run together during rollout. Expand–contract. |
| "We'll add the rollback if we need it" | Then nobody can roll back. If it was approved in the needs check, it is written now. |

## Red flags

- A schema change and the code depending on it in the same package.

## Verification

- [ ] Every needs-check item is worked out or marked `Not needed: <reason>`.
- [ ] §14–27 are filled; every owner answer is in §13; every guess is in §14 or §27.
- [ ] Domain interfaces are code; each invariant is listed; each threshold has number, reason, command.
- [ ] TASKS.md: W0 covers `check`, characterization and prefactoring (or says none is needed); greenfield has a walking skeleton; every package has `Entry:`; no XL package.
- [ ] Interfaces compiled, output and patch saved in `design/` (or the page says why not).
- [ ] A fresh reviewer read the final design; every risk that held is on the page with its consequence.
- [ ] Gate page posted, no internal codes in it; explicit approval received; statuses `approved`; ADRs moved; turn ended.
