# /blueprint

> Package: `golden`  ·  Invocation: owner command

/blueprint decides how an interviewed feature gets built and holds Gate 1, between a full /shape and /build on the medium path. The owner signs meaning and irreversibility: scenarios, invariants, contracts, domain interfaces, migrations, stack and lock-in, scope. The agent decides everything else (internal modules, packages, waves, test pyramid) and lists what it guessed.

## When to use

- /shape in full mode has finished and `SPEC.md` has `Status: interviewed`.
- The work should be sliced into packages and waves that fresh agents can run in parallel.
- An epic of a large project after /wayfinder, or a redesign of a feature (it resumes from the SPEC and updates TASKS in place).

**Not for:** a draft or missing spec (/shape); a small feature approved as a mini-spec (go straight to /build); choosing what to build across a large effort (/wayfinder); writing code, stubs or tests (/build).

## How it works

1. **Entry check.** The agent expects `Status: interviewed` in `SPEC.md`, otherwise it sends the owner back to /shape. A `docs/capability-map.md`, if present, binds the design. If an unfinished `TASKS.md` exists for anything but a redesign of this feature, it stops and asks.
2. **Facts before questions.** It establishes greenfield or brownfield, the stack and commands, the entry points and existing seams, and runs `check` on the base commit to see whether it exists and passes.
3. **Needs check.** One list with recommendations, which the owner takes or changes: load tests, metrics, healthcheck, alerts, rollback plan, feature flag, sensitive area. A declined item is recorded as `Not needed: <reason>`.
4. **Rounds.** Questions go to the owner in rounds of at most 4, through the question dialog where there is one, each with options and a recommendation, only on what changes meaning, cost or reversibility. Research spikes run now; code spikes become W0 packages.
5. **Technical part.** It appends §14–27 to `SPEC.md`: domain interfaces as real signatures without bodies, infrastructure only behind ports, contracts that change only by addition, and every threshold as a number, a reason and a command. ADR drafts go to `.scratch/<feature>/adr/`.
6. **Slicing.** It writes `TASKS.md`: tracer-bullet slices, each reachable from a program entry point (`Entry:` line), grouped into packages with file zones and ordered in waves. A critical piece gets its own package and a stronger model. W0 covers `check`, characterization tests and prefactoring; on greenfield the first slice is a walking skeleton.
7. **Design check.** The domain interfaces are compiled as stubs in a throwaway worktree, and errors are fixed in the SPEC. Then a fresh agent reads the SPEC and TASKS and looks for what will go wrong. The agent checks its evidence, fixes what it can, asks the owner about the rest, and sends a changed design to a fresh reviewer again, at most three passes.
8. **Gate 1.** One page, posted in chat and kept as §14: what the agent guessed, every risk with its consequence in plain words, scenarios, invariants, contracts, interfaces with the compile result, migrations and irreversible steps, stack and ADRs, out of scope, one line per slice. Only an explicit approval counts.
9. **On "ок".** SPEC and TASKS get `Status: approved`, ADR drafts move to `docs/adr/`, and the turn ends. The owner starts /build. Hand-editing SPEC or TASKS afterwards drops the status back to `draft`.

## Inputs and outputs

| Reads | Writes |
|---|---|
| `.scratch/<feature>/SPEC.md` (§0–13, `Status: interviewed`) | `.scratch/<feature>/SPEC.md` §14–27 (technical part, Gate 1 page) |
| `GLOSSARY.md`, ADRs, `AGENTS.md`/`CLAUDE.md`, `CODING_STANDARDS.md` | `.scratch/<feature>/TASKS.md` (slices, packages, waves) |
| `docs/capability-map.md` (if present) | `.scratch/<feature>/adr/` drafts, moved to `docs/adr/` on "ок" |
| Code, existing tests, result of `check` on the base commit | `GLOSSARY.md` (new confirmed terms) |
| `.scratch/<feature>/MODELS.md` | `.scratch/<feature>/design/`: `review.md`, `interfaces.txt`, `interfaces.patch` |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `to-tickets` | Tracer-bullet slices, demoable on their own, prefactor first, expand–contract, the slicing quiz (as a self-check) |
| Matt Pocock | `to-spec`, `tdd` | Seams: the highest one, existing ones first, as few as possible, confirmed by the owner |
| Matt Pocock | `codebase-design` | Deep modules; design it twice for contested shapes |
| Matt Pocock | `domain-modeling` | ADR threshold and short format |
| Addy Osmani | `spec-driven-development` | Full commands, boundaries (Always / Ask first / Never) |
| Addy Osmani | `planning-and-task-breakdown` | Task fields (verification, size, risk), riskiest work early |
| Addy Osmani | `api-and-interface-design` | Contract-first APIs, one error format, idempotency, Hyrum's law |
| Addy Osmani | `constraint-driven-development` | A threshold without a command is a wish |
| Addy Osmani | `shipping-and-launch` | Feature flag, rollout, rollback plan |
| Addy Osmani | `deprecation-and-migration` | Migrations and removal, condensed into a reference |

**Changed or left out:**
- One gate for the whole design, not one per phase; packages and waves are not shown at it.
- Infrastructure always sits behind ports, even with one implementation; Pocock's "two adapters make a real seam" applies only inside the domain.
- File zones per package so waves can run in parallel; no issue tracker, no `CONSTRAINTS.md`.
- Ours: the needs check, the fresh design review with every risk shown to the owner, compiling the interfaces before approval, W0, a mandatory walking skeleton on greenfield, an `Entry:` line on every slice.

## See also

- /shape — produces the interviewed SPEC this skill starts from.
- /build — executes the approved `TASKS.md`.
- /wayfinder — supplies `docs/capability-map.md` for the epics of a large project.
- `codebase-design` — module and interface vocabulary.
- `domain-and-adr` — glossary and ADR rules.
