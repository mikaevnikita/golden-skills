# golden-skills — paper

*December 2026*

## The work is always the same

Every project or feature needs, one way or another, the same sequence of work:

- Detailing requirements, non-functional requirements and user scenarios
- Designing the architecture and integrations, choosing the stack, and so on
- Breaking the work into tasks and ordering their execution
- Development and writing tests
- Code review
- Demo and acceptance of the result
- Preparing the PR

Bugs follow a different cycle: debugging, reproduction, writing a test, fixing, preparing the PR.

## What models are good and bad at

As of late 2026, frontier LLMs write code very well and fast, and they already know all the best practices. But they have a recurring set of problems:

- They cut corners.
- They forget to do something and still report success.
- They fake a test so that it passes.
- Their context drifts in long sessions.
- Their attention gets lost in a large context window, which degrades quality.
- They tend to over-engineer.
- More instructions do not raise quality. They can even lower it, because the context degrades.
- Poor planning at the start is expensive (in tokens and time) in the middle or at the end of a session, when agents have already done a lot of work.

## What this does to people

As the amount of code LLMs can generate grows, so does the amount we humans have to validate and the number of decisions we have to make.
This is exhausting, and it degrades our attention and the quality of our decisions. We are moving away from writing and reading code towards detailed planning and accepting results: checking invariants, architectural integrity, and dangerous operations and decisions. We are becoming more product-oriented.

## The conclusion

All of the above leads to one conclusion: we need fewer control points, better planning, and a convenient working environment (rails) to run development on.

Several best practices came out of this that reduce the scale of these problems:

- A small context window
- Separate tasks go to subagents
- A new task starts in a new session

## Existing approaches

Matt Pocock's and Addy Osmani's SDD/SDLC approaches already solve these problems, but each has its own focus and cost. Pocock is strong at decomposing work for a narrow context window (grilling, vertical slices, seams). Osmani is strong at verification gates and fighting sloppy work (anti-rationalization tables, Definition of Done, a full lifecycle up to launch). In places their processes are heavy, which burns tokens and time.

Other well-known frameworks optimize for something else. All of them help the model *write* code. But a late-2026 model already knows how to write it. The bottleneck has moved to **human attention** and **honest verification**, so that is the axis I compare on.

**OpenSpec** (Fission-AI). *Goal:* the human and the agent agree on intent before code is written. A change goes proposal → specs → design → tasks. It is stored as a delta against the living specs, then archived, and the specs stay the source of truth.
*Strengths:* lightweight, tool-agnostic, good for brownfield (deltas instead of rewrites), and the spec outlives the session.
*Weaknesses:* it covers only the "agree on intent" stage. There is no TDD, no independent review, no acceptance and no protection against faked tests. "Done" is a task checklist the agent ticks off itself, which is exactly the "forgets and reports success" problem. Validation checks the spec's format, not the code's behaviour. The living specs need archive discipline, or they drift away from the code. There is no context isolation.

**obra/superpowers** (Jesse Vincent). *Goal:* a methodology for long autonomous runs: brainstorming → plan of bite-sized tasks → a fresh subagent per task with a review after each → whole-branch review, in git worktrees, with strict TDD and pressure-tested skills. It runs on most agent harnesses.
*Strengths:* the strongest guardrails against an agent rationalizing its way past the process, a fresh context per task, and review against the spec. Much of this is close to golden-skills in spirit.
*Weaknesses:* the process is the default for everything. A SessionStart hook injects a bootstrap skill that says *"if you think there is even a 1% chance a skill might apply… you ABSOLUTELY MUST invoke the skill"*. Small changes pay for the full pipeline, and the context fills with process. TDD is dogmatic ("Write code before the test? Delete it."). Coverage is the inner build loop. There is no acceptance, release readiness, security or performance stage. There is also no single place where the human checks invariants and irreversible steps.

**BMAD Method**. *Goal:* emulate an agile team with persona agents (Analyst, PM, Architect, Scrum Master, Dev, QA, UX…). The chain of documents goes brief → PRD → architecture → epics → story files, and planning depth adapts to project scale.
*Strengths:* the most thorough planning. A story file packs everything the dev agent needs, which is the small-context-window idea done right. It is broad and understandable to managers.
*Weaknesses:* personas spend context but add no knowledge, because the model already knows how an architect thinks. Every document waits for human approval, which *multiplies* control points instead of reducing them. The human becomes a dispatcher who switches agents and carries artifacts between them. Quality relies on reviewing documents rather than on executable checks. The framework owns the process. As Pocock puts it about BMAD, GSD and Spec-Kit, such frameworks "take away your control and make bugs in the process hard to resolve".

| | OpenSpec | superpowers | BMAD | golden-skills |
|---|---|---|---|---|
| Optimizes for | agreeing on intent | long autonomous runs | thorough team-like planning | few human checks, honest verification |
| SDLC coverage | spec only | brainstorm → build → review | idea → stories → dev/QA | requirements → acceptance → PR, plus bugs |
| Human control points | proposal | brainstorm, plan, end of branch | every document | two per feature |
| Protection from faked tests | none | strict TDD, reviewer | QA persona | tester ≠ coder on the medium path, frozen regression test on bugs, tests against approved interfaces, invariant → test |
| Cost on a small change | low | high | high | low (short path) |
| Depends on hooks | no | yes | no | no |

Modern harnesses (for example Claude Code) already solve part of the problem: subagents, worktrees, auto mode, sandboxing, built-in code review. Our job is not to duplicate harness functionality.

So golden-skills was born: a lightweight pipeline that works in any agent environment. It is not a new methodology. It is a minimal set of rails that takes what is strong in Pocock and Osmani and drops the ceremony. I deliberately rejected hard hooks, bloated skills and universal rules for every possible stack: they only dilute the context and add bureaucracy.

## Principles

- **Two human gates per feature.** Gate 1 is design, before code. Gate 2 is acceptance, before the PR. Each is one page. The human looks only at what is expensive to fix later and what the agent cannot check itself: business meaning, irreversible steps and external contracts. Everything else is covered by a local `check` and a fresh reviewer.
- **Autonomy between the gates.** The agent stops only for escalations: a deviation from the approved design, an irreversible step (migrations, auth, payments, data deletion, secrets), a test that will not go green after N attempts, or debug leftovers in the code at /pr (code after acceptance changes only with the owner's word). A blocker is raised at once, and only the blocked task and its dependants wait.
- **Fresh context per job.** A new session per stage and a fresh subagent per work package. State lives in files (`SPEC.md`, `TASKS.md`, `DEBUG.md`, `ACCEPTANCE.md`), not in the conversation.
- **Mechanics into checks, judgement into standards.** Anything a tool can verify goes into one `check` command. Prose rules stay only for what tools cannot catch.
- **The design is checked before code.** A fresh agent looks for what will go wrong, the domain interfaces are compiled, and the owner sees every risk with its consequence before approving.
- **A skill is the difference from default behaviour.** Its body holds only what the model gets wrong without it, plus the rationalizations it uses to skip steps. Textbook material goes to `references/` or is dropped.
- **Independent, portable skills.** The skills follow the Agent Skills format, have no router and do not reference each other's files. Without subagents or worktrees they degrade to sequential work in one session.

## How golden-skills addresses the problems

| Problem | Mechanism | Skills |
|---|---|---|
| Cuts corners; forgets and reports success | One aggregate `check` (lint, types, tests, architecture imports) runs after every green step and before "done". In `ACCEPTANCE.md` every invariant maps to a test, and an invariant without a test is a red line. The agent runs the app itself and walks the "how to try it" steps, including one that must fail. | build, prove |
| Fakes tests | On the medium path the tester and the coder are different fresh agents, and the coder never edits tests; tests are written against the domain interfaces approved at Gate 1. On the bug path the red regression test written by /diagnose is frozen. A small feature runs in one session, test first, and a fresh reviewer checks the tests. Tests that are hard to fool: property, differential, E2E, plus the question "what could look right and be wrong?" | tdd, build, diagnose, fix |
| Context drift in long sessions | Memory on disk (`.scratch/<feature>/`), a new session per stage, a fresh subagent per package, and one shared `GLOSSARY.md` | all |
| Attention lost in a large window | Short SKILL.md files with details in `references/`, loaded on demand. Commands the human invokes are split from disciplines the model loads by description. `CLAUDE.md` is kept to about 40 lines. | all |
| Over-engineering | "Minimal, surgical" rules, a fresh reviewer with a "what is unnecessary" lens, `/tidy`, a threshold for writing an ADR, and deep-module design vocabulary | review-code, tidy, codebase-design |
| More instructions ≠ better | Each skill is a delta from default behaviour, meant to be checked by running the task without it. `/retro` adds a rule only with a link to the real failure, and turns mechanics into checks rather than prose. | all, retro |
| Poor planning is paid for late | `/shape` asks questions and offers a recommended answer to each. `/blueprint` slices the work into vertical slices, packages and waves before any code. Greenfield starts with a mandatory walking skeleton. `/wayfinder` handles large projects. | shape, blueprint, wayfinder |
| Human fatigue | Two one-page gates, questions in plain language with options and a recommendation, blockers that hold only their own task, and a risk level set by risky paths declared in `CLAUDE.md`, not by the agent's opinion. `ACCEPTANCE.md` is the only document the owner has to read. | blueprint, prove |
| Duplicating the harness | No hooks, router or personas. Auto mode, sandbox and CI are environment setup. Built-in reviewers read our `REVIEW.md`. An optional enforcement layer (deny rules, a Stop hook on `check`) is only suggested by `/retro`, and no skill depends on it. `/review-code` and `/tidy` exist despite the built-in `/code-review` and `/simplify` because they are portable to any harness; `/review-code` also reviews against the approved SPEC and Definition of Done rather than the diff alone, and saves its report to `.scratch/` for `/prove`. | packaging, retro |

The paths:

```
Bug:            /diagnose → [fix gate] → /fix → /review-code → /prove [Gate 2] → /pr
Small feature:  /shape (short) [light Gate 1] → /build → /review-code → /prove [Gate 2] → /pr
Medium feature: /shape → /blueprint [Gate 1] → /build → /review-code → /prove [Gate 2] → /pr
Large project:  /wayfinder [map gate] → each epic follows the medium path
```

The core set covers this path. Specialised skills (security and performance audits, observability, frontend, onboarding and explanation) are optional modules, installed separately when needed.

## Limitations

- No memory across projects. What is learned flows only through `/retro` into `CLAUDE.md`, `CODING_STANDARDS.md`, `REVIEW.md` and checks.
- External CI and colleagues' review of the PR are out of scope.
- It is built for one experienced engineer who owns the decisions, not for a team with separate roles.
- Without subagents or worktrees the process still works, but sequentially and more slowly.

But remember: this is only a scaffold. Every engineer should adapt the SDLC to their own project and tasks, and write skills only when they hit a real, recurring pain.
