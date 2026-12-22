<p align="center">
  <img src="assets/banner.jpg" alt="golden-skills: wayfinder, shape, blueprint, build, review-code, tidy, prove, pr, retro" width="100%">
</p>

<p align="center">
  <a href="https://github.com/mikaevnikita/golden-skills/releases"><img src="https://img.shields.io/github/v/release/mikaevnikita/golden-skills?color=B8862B&label=release" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-2B2B2B" alt="License: MIT"></a>
  <a href="https://agentskills.io"><img src="https://img.shields.io/badge/format-Agent%20Skills-B8862B" alt="Agent Skills format"></a>
  <a href="docs/install.md"><img src="https://img.shields.io/badge/works%20with-Claude%20Code%20%C2%B7%20Codex%20%C2%B7%20Gemini%20CLI%20%C2%B7%20Cursor%20%C2%B7%20OpenCode-4FA3A5" alt="Works with Claude Code, Codex, Gemini CLI, Cursor, OpenCode"></a>
  <a href="CONTRIBUTING.md"><img src="https://img.shields.io/badge/PRs-welcome-brightgreen" alt="PRs welcome"></a>
</p>

<p align="center">
  <b>Lightweight SDLC rails for coding agents, with two human gates per feature.</b>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#skills">Skills</a> ·
  <a href="#comparison">Comparison</a> ·
  <a href="#faq">FAQ</a> ·
  <a href="docs/skills/README.md">Docs</a> ·
  <a href="PAPER.md">Paper</a> ·
  <a href="CHANGELOG.md">Changelog</a>
</p>

---

A late-2026 model already knows how to write code. What it still does is cut corners, report success on work it did not finish, fake tests and drift in long sessions. Meanwhile the human drowns in things to review. golden-skills is a small set of [Agent Skills](https://agentskills.io) that takes what is strong in [Matt Pocock's skills](https://github.com/mattpocock/skills) (decomposition for a narrow context window) and [Addy Osmani's agent-skills](https://github.com/addyosmani/agent-skills) (verification gates and Definition of Done), and drops the ceremony. You get two one-page checkpoints per feature and honest, executable verification between them. There are no hooks, no router and no personas, and it works in any agent harness.

The reasoning behind it is in [PAPER.md](PAPER.md).

## Quick start

golden-skills ships as four packages. Install the core; add a module only when a project needs it. The core works without any module.

**Claude Code**

```bash
claude plugin marketplace add mikaevnikita/golden-skills
claude plugin install golden@golden-skills
# optional modules
claude plugin install golden-audit@golden-skills
claude plugin install golden-frontend@golden-skills
claude plugin install golden-learn@golden-skills
```

Commands answer to the bare name (`/build`) and to the namespaced one (`/golden:build`).

**Any agent with Agent Skills support** (Cursor, OpenCode, Windsurf, Amp, Pi, ...)

```bash
npx skills@latest add mikaevnikita/golden-skills -a <agent>
```

Codex, Gemini CLI and manual install are covered in [docs/install.md](docs/install.md). Pick one install method per agent: installing the same skills twice gives you every skill twice.

Then start with whichever path fits the work: `/shape` for a feature, `/diagnose` for a bug, `/wayfinder` for something too large and foggy to plan in one go.

## How it works

Every piece of work takes one of four paths:

```
Bug:            /diagnose → [fix gate] → /fix → /review-code → /prove [Gate 2] → /pr
Small feature:  /shape (short) [light Gate 1] → /build → /review-code → /prove [Gate 2] → /pr
Medium feature: /shape → /blueprint [Gate 1] → /build → /review-code → /prove [Gate 2] → /pr
Large project:  /wayfinder [map gate] → each epic follows the medium path
```

**Gate 1** is the design, approved before any code. **Gate 2** is acceptance: one page, `ACCEPTANCE.md`, read before the PR. At each gate the human looks only at what is expensive to fix later and what the agent cannot check itself: business meaning, irreversible steps and external contracts. Between the gates the agent works on its own and stops only for escalations.

In the diagram, gold hexagons are your stops and plain boxes run on their own. A gate passes only on your explicit approval.

```mermaid
flowchart LR
    B0(["<b>bug</b>"]) --> B1["/diagnose<br/>proved cause,<br/>red regression test"] --> B2{{"fix gate"}} --> B3["/fix<br/>minimal fix,<br/>test stays frozen"] --> B4["/review-code<br/>one fresh reviewer"] --> B5["/prove<br/>short mode"] --> B6{{"Gate 2"}} --> B7["/pr<br/>draft PR"]

    S0(["<b>small</b>"]) --> S1["/shape short<br/>mini-spec,<br/>TASKS.md P1"] --> S2{{"light Gate 1"}} --> S3["/build<br/>one session,<br/>test first"] --> S4["/review-code<br/>one fresh reviewer"] --> S5["/prove<br/>short mode"] --> S6{{"Gate 2"}} --> S7["/pr<br/>draft PR"]

    M0(["<b>medium</b>"]) --> M1["/shape<br/>business part<br/>of SPEC.md"] --> M2["/blueprint<br/>design, TASKS.md,<br/>fresh design check"] --> M3{{"Gate 1"}} --> M4["/build<br/>waves: fresh tester,<br/>then fresh coder"] --> M5["/review-code<br/>fresh reviewer<br/>per lens"] --> M6["/prove<br/>checker and walker"] --> M7{{"Gate 2"}} --> M8["/pr<br/>draft PR"]

    L0(["<b>large</b>"]) --> L1["/wayfinder<br/>decision tickets,<br/>one per session"] --> L2{{"map gate"}} --> L3["each epic:<br/>the medium path"]
    L2 -.->|"decision destination"| L4["ADRs,<br/>no epics"]

    classDef gate fill:#B8862B,color:#fff,stroke:#7A5A1C
    class B2,B6,S2,S6,M3,M7,L2 gate
```

| Path | Fits | Your stops (gates) | What is skipped | Started with |
|---|---|---|---|---|
| Bug | Something that used to work is broken, a regression between two refs, or something got slow. Behaviour that was never specified is a missing requirement and goes to the medium path. | Fix gate: one file, `DEBUG.md`, with the proved cause and the proposed approach. Then Gate 2. | `/shape` and `/blueprint`. The red regression test from `/diagnose` is frozen, so `/fix` cannot weaken it. `/prove` runs in short mode. | `/diagnose` |
| Small feature | A feature one short interview can settle: one session, 3–10 questions. | Light Gate 1: the mini-spec, approved in chat. Then Gate 2. | `/blueprint`. `/shape` in short mode writes the mini-spec and `TASKS.md` with it as package P1; `/build` runs it in one session, test first; one fresh reviewer carries every lens; `/prove` runs in short mode. | `/shape`, which proposes short mode |
| Medium feature | New behaviour that needs a full interview, a technical design and slicing into packages and waves. | Gate 1: one page with scenarios, invariants, contracts, interfaces, migrations, stack and scope. Then Gate 2. | Nothing. | `/shape` in full mode, then `/blueprint` |
| Large project | An effort that needs more than one session and has no visible route, or a product build with several independently testable capabilities. | The map gate on `docs/capability-map.md`, then Gate 1 and Gate 2 for each epic. | A decision destination ends at the map gate with its ADRs, with no epics. | `/wayfinder` |

A short mode becomes elevated, with every acceptance block in full, only when the diff touches a risky path declared in `CLAUDE.md`/`AGENTS.md`, never by the agent's opinion.

## Project setup the skills expect

- One aggregate `check` command (lint, types, tests, architecture imports) named in `CLAUDE.md`/`AGENTS.md`. `/blueprint` proposes one if it is missing.
- `.scratch/` in `.gitignore`. Working files (`SPEC.md`, `TASKS.md`, `DEBUG.md`, `ACCEPTANCE.md`) live there, not in the conversation.
- `GLOSSARY.md` at the root. The first skill that agrees a term creates it.
- Recommended, not required by any skill: auto mode or a permissive allowlist, sandboxing, deny rules for destructive git commands and for reading secrets. `/retro` can propose an optional enforcement layer.

## Skills

A **command** is invoked by you as `/name`. A **discipline** is loaded by the agent on its own when its description matches the task. Each skill has a page in [docs/skills](docs/skills/README.md) with how it works, its inputs and outputs, and what it borrowed.

### golden (core)

| Skill | Type | What it does |
|---|---|---|
| [/shape](docs/skills/shape.md) | command | Interview the owner until you share one understanding; write the business part of `SPEC.md` (or a short mini-spec) |
| [/blueprint](docs/skills/blueprint.md) | command | Technical design, slicing plan in `TASKS.md` and draft ADRs, then Gate 1 |
| [/build](docs/skills/build.md) | command | Build the approved plan wave by wave (fresh tester, then fresh coder), or a small feature in one session |
| [/review-code](docs/skills/review-code.md) | command | Fresh reviewer per lens, fixes reviewed again by a fresh one, `REVIEW-REPORT.md` |
| [/prove](docs/skills/prove.md) | command | Gate 2: fresh acceptance checks into `ACCEPTANCE.md` with a READY / NOT READY verdict |
| [/pr](docs/skills/pr.md) | command | Squash the accepted tip, strip workflow files, open a self-contained draft PR |
| [/diagnose](docs/skills/diagnose.md) | command | Find a bug's proved cause and lock it with a red regression test; ends at the fix gate |
| [/fix](docs/skills/fix.md) | command | Turn the frozen red test green with the minimal fix at the proved cause |
| [/wayfinder](docs/skills/wayfinder.md) | command | Chart a large, foggy effort as decision tickets; converge on a capability map and the map gate |
| [/tidy](docs/skills/tidy.md) | command | Simplify working code without changing behaviour, one commit per simplification |
| [/retro](docs/skills/retro.md) | command | Find where the agent struggled and propose fixes to its environment, not its code |
| [`tdd`](docs/skills/tdd.md) | discipline | Test first: stated seams, red before green, expected values from an independent source |
| [`codebase-design`](docs/skills/codebase-design.md) | discipline | Vocabulary and rules for modules, interfaces, seams and contracts |
| [`domain-and-adr`](docs/skills/domain-and-adr.md) | discipline | Domain language in `GLOSSARY.md` and decision records (ADRs) |

### golden-audit

| Skill | Type | What it does |
|---|---|---|
| [/secure](docs/skills/secure.md) | command | Deep security audit (threat model, OWASP Top 10, PoCs) into `SECURITY.md`; fixes nothing |
| [/perf](docs/skills/perf.md) | command | Performance audit against SPEC thresholds with a base delta into `PERF.md`; fixes nothing |
| [`observability`](docs/skills/observability.md) | discipline | Rules for logs, metrics, traces and alerts in code |

### golden-frontend

| Skill | Type | What it does |
|---|---|---|
| [`frontend-ui`](docs/skills/frontend-ui.md) | discipline | Rules for UI code: component shape, state, design system, screen states, responsive |
| [`browser-testing`](docs/skills/browser-testing.md) | discipline | See and test what runs in a real browser; component and E2E tests |

### golden-learn

| Skill | Type | What it does |
|---|---|---|
| [/explain](docs/skills/explain.md) | command | Explain one mechanism traced through the real code, read-only |
| [/tour](docs/skills/tour.md) | command | Multi-session onboarding into the project with lessons, quizzes and exercises |
| [/wait-what](docs/skills/wait-what.md) | command | Re-pitch the agent's last message plainly, with the missing context |

## What it fixes

| Problem | Mechanism |
|---|---|
| Cuts corners; forgets and reports success | One aggregate `check` after every green step and before "done"; every invariant in `ACCEPTANCE.md` maps to a test; the agent walks the "how to try it" steps itself, including one that must fail |
| Fakes tests | On the medium path the tester and the coder are different fresh agents, and the coder never edits tests; on the bug path the red regression test is frozen |
| Context drift and lost attention | State on disk in `.scratch/<feature>/`, a new session per stage, a fresh subagent per package, short `SKILL.md` files with details in `references/` |
| Over-engineering | A fresh reviewer with a "what is unnecessary" lens, `/tidy`, an ADR threshold, deep-module vocabulary |
| Poor planning paid for late | `/shape` offers a recommended answer to each question; a fresh agent checks the design and the interfaces are compiled before the owner approves; `/blueprint` slices into vertical slices before any code; greenfield starts with a walking skeleton |
| Human fatigue | Two one-page gates, questions in plain language with options and a recommendation, blockers that hold only their own task, a risk level set by risky paths declared in `CLAUDE.md`, not by the agent's opinion |

The full table, with the skills behind each row, is in [PAPER.md](PAPER.md#how-golden-skills-addresses-the-problems).

## Principles

- **Two human gates per feature.** Design before code, acceptance before the PR. Everything else is covered by `check` and a fresh reviewer.
- **Autonomy between the gates.** The agent stops only for a deviation from the approved design, an irreversible step (migrations, auth, payments, data deletion, secrets), a test that will not go green after N attempts, or debug leftovers at `/pr`. A blocker is raised at once, and only the blocked task and its dependants wait.
- **The design is checked before code.** A fresh agent looks for what will go wrong, and the owner sees every risk with its consequence before approving.
- **Fresh context per job.** A new session per stage, a fresh subagent per work package, state in files.
- **Mechanics into checks, judgement into standards.** Anything a tool can verify goes into `check`. Prose rules stay only for what tools cannot catch.
- **A skill is the difference from default behaviour.** Its body holds only what the model gets wrong without it, plus the rationalizations it uses to skip steps.
- **Independent, portable skills.** No router, no hooks, and no skill references another skill's files. Without subagents or worktrees the process degrades to sequential work in one session.

## Comparison

OpenSpec, superpowers and BMAD all help the model *write* code; the bottleneck has moved to human attention and honest verification. [OpenSpec](https://github.com/Fission-AI/OpenSpec) covers only agreeing on intent, and "done" is a checklist the agent ticks itself. [superpowers](https://github.com/obra/superpowers) has strong guardrails, but its process is the default for everything, so small changes pay for the full pipeline. [BMAD](https://github.com/bmad-code-org/BMAD-METHOD) plans thoroughly, but personas spend context and every document waits for approval, which multiplies control points.

| | OpenSpec | superpowers | BMAD | golden-skills |
|---|---|---|---|---|
| Optimizes for | agreeing on intent | long autonomous runs | thorough team-like planning | few human checks, honest verification |
| SDLC coverage | spec only | brainstorm → build → review | idea → stories → dev/QA | requirements → acceptance → PR, plus bugs |
| Human control points | proposal | brainstorm, plan, end of branch | every document | two per feature |
| Protection from faked tests | none | strict TDD, reviewer | QA persona | tester ≠ coder on the medium path, frozen regression test on bugs, tests against approved interfaces, invariant → test |
| Cost on a small change | low | high | high | low (short path) |
| Depends on hooks | no | yes | no | no |

The goal, strengths and weaknesses of each are in [PAPER.md](PAPER.md#existing-approaches).

## Limitations

- No memory across projects. What is learned flows only through `/retro` into `CLAUDE.md`, `CODING_STANDARDS.md`, `REVIEW.md` and checks.
- External CI and colleagues' review of the PR are out of scope.
- Built for one experienced engineer who owns the decisions, not a team with separate roles.

This is a scaffold. Adapt the process to your project, and write new skills only when you hit a real, recurring pain.

## FAQ

<details>
<summary><b>Will my team see it?</b></summary>

Only what is meant for them. Working files (`SPEC.md`, `TASKS.md`, `DEBUG.md`, `ACCEPTANCE.md`, review reports) live in `.scratch/`, which is in `.gitignore`. `/pr` squashes the accepted work into one commit on a fresh branch, removes `.scratch/` from that commit (it stays on disk for `/retro`) and writes a self-contained draft PR with no `.scratch` paths or internal IDs. What does reach the repository is project knowledge: code, tests, `GLOSSARY.md`, ADRs in `docs/adr/` and, on the large path, `docs/capability-map.md`.
</details>

<details>
<summary><b>How do I update?</b></summary>

In Claude Code, refresh the marketplace, then update each installed plugin and restart:

```bash
claude plugin marketplace update golden-skills
claude plugin update golden@golden-skills
```

In Codex, run `codex plugin marketplace upgrade golden-skills`. With the `skills` installer, run `npx skills@latest update`. For Gemini CLI or a manual copy, install the new version the same way you installed the first. All routes, including Claude Code auto-update, are in [docs/install.md](docs/install.md#updating). What changed is in [CHANGELOG.md](CHANGELOG.md).
</details>

<details>
<summary><b>Which models does it use?</b></summary>

The first command of a feature checks which harness it runs in and which models you have there, then offers standard settings: a strong model for design and review, an everyday one for coding and tests (in Claude Code, Opus and Sonnet). You can choose your own. The answer is saved in `.scratch/<feature>/MODELS.md` and reused by later commands. The full table is in [docs/install.md](docs/install.md#models-reasoning-and-window).
</details>

<details>
<summary><b>Can I use the core without the modules?</b></summary>

Yes. The core never depends on a module. Where a module would help, a core skill names it "if installed": `/review-code` runs diff-level security and performance lenses itself and leaves the deep audits to `/secure` and `/perf` when `golden-audit` is there.
</details>

<details>
<summary><b>Does it work without subagents?</b></summary>

Yes, sequentially and more slowly. `/build` has a degraded mode: the same checks, with packages run one after another instead of in parallel worktrees. `/review-code` and `/prove` need a context that did not write the code, so if the current session built it, they ask you to `/clear` and run them again; a fresh session then plays each reviewer or checker role in turn.
</details>

<details>
<summary><b>How is /review-code different from Claude Code's built-in /code-review?</b></summary>

It reviews against what you approved, not the diff alone: the SPEC and the Definition of Done. It runs one fresh reviewer per lens, opens every cited `file:line` before acting on a finding, fixes Critical and Required findings, has a fresh subagent review the fixes, and saves `REVIEW-REPORT.md` to `.scratch/`, where `/prove` reads it. It is also portable to any harness. Claude Code's built-in reviewers still read your root `REVIEW.md`, so you can use both.
</details>

## Credits

golden-skills is built on two MIT-licensed projects and one article. Most skills combine both; each skill page lists exactly what was taken and what was changed or left out.

| Source | What we took | How |
|---|---|---|
| **Matt Pocock**, [mattpocock/skills](https://github.com/mattpocock/skills) (MIT) | Grilling with a recommended answer, the glossary and ADR threshold, seams and deep-module vocabulary, tracer-bullet slicing, fresh subagents per unit of work, the `wayfinder` decision map, `retro`, the PR shape, `teach` and `wait-what` | Adapted text and ideas |
| **Addy Osmani**, [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) (MIT) | Verification gates, Definition of Done, anti-rationalization tables, release-readiness checks, contract-first APIs, and the audit and frontend material | Adapted text and ideas |
| **Lydia Hallie**, [Rethinking Claude Code best practices](https://claude.dev/blog/rethinking-claude-code-best-practices/) | Tests that are hard to fool, an agent that walks the running app in `/prove`, root `REVIEW.md`, risk levels from declared risky paths, the optional enforcement layer `/retro` can propose | Ideas only, no text |

Per skill, the sources are:

| Skill | From Matt Pocock | From Addy Osmani |
|---|---|---|
| /shape | `grilling`, `domain-modeling`, `to-spec` | `interview-me`, `idea-refine`, `spec-driven-development` |
| /blueprint | `to-tickets`, `to-spec`, `codebase-design`, `domain-modeling` | `spec-driven-development`, `planning-and-task-breakdown`, `api-and-interface-design`, `shipping-and-launch` |
| /build | `implement-spec`, `tdd` | `/build` command, `incremental-implementation`, `context-engineering`, `doubt-driven-development` |
| /review-code | `code-review`, `implement-spec` | `code-review-and-quality`, `code-simplification`, reviewer agents, Definition of Done |
| /prove | — | `shipping-and-launch`, `/ship` command, Definition of Done |
| /pr | `pr`, `implement-spec` | `git-workflow-and-versioning` |
| /diagnose, /fix | `diagnosing-bugs` | `debugging-and-error-recovery` |
| /wayfinder | `wayfinder`, `grilling` | `spec-driven-development` (capability map) |
| /tidy | — | `code-simplification` |
| /retro | `retro`, `writing-for-agents` | `context-engineering` |
| `tdd` | `tdd` | `test-driven-development` |
| `codebase-design` | `codebase-design` | `api-and-interface-design` |
| `domain-and-adr` | `domain-modeling` | `documentation-and-adrs` |
| /secure, /perf, `observability` | — | `security-and-hardening`, `performance-optimization`, `observability-and-instrumentation`, auditor agents |
| `frontend-ui`, `browser-testing` | `tdd` (E2E after behaviour) | `frontend-ui-engineering`, `browser-testing-with-devtools` |
| /explain, /tour, /wait-what | `teach`, `ask-matt`, `wait-what` | — |

Ours, found in neither source: the two-gate model, tester and coder as separate fresh agents, the frozen regression test and the owner gate between `/diagnose` and `/fix`, and acceptance as one page with every invariant mapped to a test.

## Contributing

Issues and PRs are welcome; see [CONTRIBUTING.md](CONTRIBUTING.md). Before a PR, check the package:

```bash
scripts/validate.sh          # names, links, skill independence, shared copies, manifests
claude plugin validate .     # Claude Code marketplace and plugin manifests
```

## Releases

Versions follow [Semantic Versioning](https://semver.org/), and all four plugins share one version. Each release is listed in [CHANGELOG.md](CHANGELOG.md) and on the [releases page](https://github.com/mikaevnikita/golden-skills/releases). Plugin managers pick up a new version through the marketplace; see [How do I update?](#faq).

## License

MIT, by Nikita Mikaev; portions adapted from Matt Pocock's and Addy Osmani's projects keep their copyright and permission notices. See [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md).
