# SPEC.md: technical part (§14–27)

Append this to the existing `.scratch/<feature>/SPEC.md`, after §13. Write in the owner's language; keep the numbers and headings, because /build, /review-code, /prove and, if installed, /secure and /perf refer to sections by number. Change the status line in §0 to `Status: draft (design)` when you start. A section with nothing to say gets `—`; a section the needs check declined gets `Not needed: <reason>`.

```markdown
## 14. Gate 1
## 15. Current state
## 16. Stack and commands
## 17. Design of the change
## 18. Contracts
## 19. Domain invariants
## 20. Alternatives and ADRs
## 21. Scenarios
## 22. Test strategy
## 23. NFR and thresholds
## 24. Boundaries
## 25. Rollout
## 26. Risks
## 27. Assumptions and spikes
```

## Section guidance

**§14 Gate 1.** The one page the owner signs, in the order given in SKILL.md. Written last, kept at the top of the technical part. Plain words first; each line ends with the section that holds the detail, in brackets, and the chat version drops the brackets. Nothing here that is not elsewhere in the SPEC.

**§15 Current state.** Greenfield: one line. Brownfield: what exists in the area today and how it behaves, the code paths the change touches, what has tests and what does not. List the **characterization tests** to write before any change (the current behaviour, pinned as it is, bugs included), and note the bugs you found rather than fixing them.

**§16 Stack and commands.**
- Language, framework, key dependencies with versions; a new dependency is a decision (ADR threshold).
- Full commands with flags: build, test (whole suite and one file), lint, typecheck, run locally, and the aggregate `check`. If `check` is missing or red on the base commit, say so here: W0 fixes it. `check` runs from a fresh clone, stays fast (about two minutes), ends with a short list of what failed, and exits non-zero on any failure; anything slower is a separate named command here, run per wave and at review, not part of `check`.
- Untracked fixtures the tests need (gitignored data, local env files), so /build can copy them into each worktree.
- Project structure and code style (a real snippet beats paragraphs): **only** for greenfield, or when `AGENTS.md`/`CLAUDE.md` does not already cover them.

**§17 Design of the change.**
- Modules built or changed, each with what it hides. Prefer deep modules: a small interface over a lot of behaviour.
- **Domain interfaces as code**: domain types, use cases, ports. Signatures, plus invariants, errors and ordering as comments or types; no bodies. Make illegal states unrepresentable where the language allows (variants instead of flag combinations, distinct ID types).
- Dependencies by category, which sets the test strategy: in-process code is called directly and tested directly; every infrastructure dependency (local like a database or files, remote owned services, true externals) sits behind a port. Domain and use-case tests run against in-memory adapters; each production adapter gets its own tests against the real thing where it can run locally (a real database, a temp dir), and against a fake at the system edge where it cannot.
- **Feature with UI**: a screen design contract per screen: the job of the screen, the primary action, states (loading, empty, error, success), responsive rules, and what you are deliberately not doing (the look you reject). No UI → omit.

**§18 Contracts.** Only what applies: API (OpenAPI or a precise table), schema/ER changes, events and message formats, one error format for the whole surface, idempotency for retried operations (key, window, what a duplicate returns), pagination, versioning and backward compatibility. Changes are additive: a new optional field, a new endpoint; never a changed meaning under an old name. Validate at the system edges. Updated OpenAPI/ER files live in the repo, not here: link them.
**Migrations** go in a separate block here: each one with expand / migrate / contract phases, its down path, whether it is reversible, and the data at risk. An irreversible step is marked as such and appears in the Gate 1 block.

**§19 Domain invariants.** An explicit numbered list, `I-n: <rule that must always hold>`, with the module that enforces it. At acceptance each becomes "invariant → test"; an invariant nothing can test is a defect here, not later.

**§20 Alternatives and ADRs.** For each real choice: the options, the pick, one line on why. Link the ADR drafts in `.scratch/<feature>/adr/`. Choices below the ADR threshold stay here and nowhere else.

**§21 Scenarios.** `S-n` in Given / When / Then, each tracing to a user story, with expected values as literals (amounts, messages, states) so tests can assert them without interpretation. Cover the error, empty, permission and concurrency cases from §5. Each scenario names its test level (unit / integration / e2e). End with a trace matrix: `US-n → S-n → package`. A US with no scenario, or a scenario with no package, is a gap.

**§22 Test strategy.**
- **Seams**: each one with what it **catches**, what it **misses** and what it costs to run. The confirmed seam first.
- Pyramid as a guide: ~80% small (in-process, milliseconds), ~15% medium (real local dependencies), ~5% large (whole system or browser). Browser and e2e tests come after the behaviour works at a faster seam.
- Prior art: existing tests to imitate, by path.
- **Hard-to-fool tests**, where they fit: a domain invariant from Gate 1 → a **property** test (generated inputs against the invariant); a migration, refactor or rewrite of existing behaviour → a **differential** test (the same inputs through the old and the new code, outputs compared; record the old outputs first); a key scenario → one **end-to-end** test through the real flow. Name for each what could look right and still be wrong. Keep the set small.
- Load tests, if approved in the needs check: tool, scenario, profile (users, ramp, duration), pass condition linked to §23. Otherwise `Not needed: <reason>`.
- What is deliberately not tested, with the reason (no independent source of truth for the expected value: wiring, config, plain delegation).

**§23 NFR and thresholds.** A table, one row per threshold:

| Metric | Number | Reason | Command |
|---|---|---|---|

A number without a command is a wish: give the command, or move the row to §27 as `not measured` with why. Defaults to offer when the owner named none, each with its reason:
- Coverage of changed lines ≥ 80%; project coverage must not fall (ratchet, tolerance 0.5%); domain coverage threshold as set in the project config.
- Dependency audit: nothing high or critical.
- Performance (only when the feature has a performance surface): p95 API latency < 200 ms; JS bundle < 200 KB gzip per entry; Core Web Vitals "Good" (LCP ≤ 2.5 s, INP ≤ 200 ms, CLS ≤ 0.1).
- Mutation score ≥ 60% on the domain, only if the project already runs mutation testing.
Measure first and hold the line when there is no target ("measure and hold"). Performance commands are run several times; say how many. At least one check must come from a tool the agent did not write (the test runner's coverage, a linter, an audit), not only from tests written in this feature.

**§24 Boundaries.** Three tiers for the agents that build this:
- **Always**: e.g. run `check` before saying done; follow the domain interfaces in §17.
- **Ask first**: e.g. a new dependency, a schema change beyond §18, touching CI config.
- **Never**: e.g. commit secrets, edit vendored code, delete or skip a failing test.
**Sensitive area**, if approved in the needs check: trust boundaries (where untrusted input enters, who is authenticated where) and assets (what an attacker wants) in a few lines; /secure, if installed, checks against it. Add its tiers to the three above, for example:
- **Always**: validate external input at the boundary with a schema and use only the parsed value; check authorization on the resource, not only authentication; parameterize every query.
- **Ask first**: a change to auth logic; a new category of sensitive data stored; a new external integration, CORS change or file upload handler.
- **Never**: log passwords, tokens or full card numbers; trust client-side validation as a boundary; pass user data or model output to `eval`, `innerHTML`, a shell or a raw query.
Otherwise `Not needed: <reason>`.

**§25 Rollout.** Each part only if approved in the needs check; otherwise `Not needed: <reason>`.
- **Feature flag**: name, owner, removal date, default; both states tested in `check`.
- **Rollback**: triggers (e.g. error rate > 2× baseline, p95 > X ms), steps (flag off, or revert and redeploy), database (each migration's down path, what happens to data written by the new code), expected time.
- **Rollout thresholds**: what lets it advance, hold, or roll back.
- **Monitoring**: the metrics to add, where they are emitted, which dashboards.
- **Healthcheck**: endpoint or command, what it checks (liveness: process up; readiness: dependencies such as DB and queues reachable), expected response; covered by a test.
- **Alerts**: condition; threshold and duration with their source (SLO or history); severity page or ticket; who gets it; runbook in three lines (what it means, first check, escalate). Every alert is actionable.

**§26 Risks.** `What can go wrong | What it means for users, money, data or time | Trigger | Mitigation | Found by`. Plain words, no codes; the design review's risks are here too. Risky work also moves early in TASKS.

**§27 Assumptions and spikes.**
- Assumptions: `(agent's assumption) <what> — check: <how>`, heaviest first.
- Spikes: `SP-n <question> — research: <finding>` or `— code: W0 package Pn, timebox <…>, result: <…>`.
- Not measured: thresholds from §23 without a command yet, and why.
