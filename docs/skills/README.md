# Skills

One page per skill. A **command** is invoked by the owner as `/name`. A **discipline** is loaded by the agent on its own when its description matches the task.

The paths:

```
Bug:            /diagnose → [fix gate] → /fix → /review-code → /prove [Gate 2] → /pr
Small feature:  /shape (short) [light Gate 1] → /build → /review-code → /prove [Gate 2] → /pr
Medium feature: /shape → /blueprint [Gate 1] → /build → /review-code → /prove [Gate 2] → /pr
Large project:  /wayfinder [map gate] → each epic follows the medium path
```

## golden (core)

| Skill | Type | One-line purpose |
|---|---|---|
| [/shape](shape.md) | command | Interview the owner until you share one understanding; write the business part of `SPEC.md` (or a short mini-spec) |
| [/blueprint](blueprint.md) | command | Technical design, slicing plan in `TASKS.md` and draft ADRs, then Gate 1 |
| [/build](build.md) | command | Build the approved plan wave by wave (fresh tester, then fresh coder), or a small feature in one session |
| [/review-code](review-code.md) | command | Fresh reviewer per lens, fixes reviewed again by a fresh one, `REVIEW-REPORT.md` |
| [/prove](prove.md) | command | Gate 2: fresh acceptance checks into `ACCEPTANCE.md` with a READY / NOT READY verdict |
| [/pr](pr.md) | command | Squash the accepted tip, strip workflow files, open a self-contained draft PR |
| [/diagnose](diagnose.md) | command | Find a bug's proved cause and lock it with a red regression test; ends at the fix gate |
| [/fix](fix.md) | command | Turn the frozen red test green with the minimal fix at the proved cause |
| [/wayfinder](wayfinder.md) | command | Chart a large, foggy effort as decision tickets, converge on a capability map and the map gate |
| [/tidy](tidy.md) | command | Simplify working code without changing behaviour, one commit per simplification |
| [/retro](retro.md) | command | Find where the agent struggled and propose fixes to its environment, not its code |
| [`tdd`](tdd.md) | discipline | Test first: stated seams, red before green, expected values from an independent source |
| [`codebase-design`](codebase-design.md) | discipline | Vocabulary and rules for modules, interfaces, seams and contracts |
| [`domain-and-adr`](domain-and-adr.md) | discipline | Domain language in `GLOSSARY.md` and decision records (ADRs) |

## golden-audit

| Skill | Type | One-line purpose |
|---|---|---|
| [/secure](secure.md) | command | Deep security audit (threat model, OWASP Top 10, PoCs) into `SECURITY.md`; fixes nothing |
| [/perf](perf.md) | command | Performance audit against SPEC thresholds with a base delta into `PERF.md`; fixes nothing |
| [`observability`](observability.md) | discipline | Rules for logs, metrics, traces and alerts in code |

## golden-frontend

| Skill | Type | One-line purpose |
|---|---|---|
| [`frontend-ui`](frontend-ui.md) | discipline | Rules for UI code: component shape, state, design system, screen states, responsive |
| [`browser-testing`](browser-testing.md) | discipline | See and test what runs in a real browser; component and E2E tests |

## golden-learn

| Skill | Type | One-line purpose |
|---|---|---|
| [/explain](explain.md) | command | Explain one mechanism traced through the real code, read-only |
| [/tour](tour.md) | command | Multi-session onboarding into the project with lessons, quizzes and exercises |
| [/wait-what](wait-what.md) | command | Re-pitch the agent's last message plainly, with the missing context |
