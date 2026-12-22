# TASKS.md: slicing plan

`.scratch/<feature>/TASKS.md` is the build plan for fresh agents, and the queue later work is appended to (acceptance remarks, bugs, owner requests, blockers: see [tasks-queue.md](tasks-queue.md)); you create it with `Source: design` packages. /build executes it and does not re-slice; if it finds overlapping files or a slice that cannot be built as written, it escalates. Write it so an agent with no memory of this session can pick up any package from it plus the SPEC.

## Skeleton

```markdown
# TASKS: <feature>

Status: draft · SPEC: ./SPEC.md · Base: <branch>@<sha> · Date: <YYYY-MM-DD>

## Waves
W0: P0 (check / characterization / prefactor / spike)
W1: P1 ∥ P2
W2: P3 (← P1)

## Slices (for the owner)
- P1 — <what I will show when it is done>
- P2 — …

## P1 — <behaviour you can show>
- Source: design · Approved: Gate 1 · Run by: /build
- Blocked by: — | P0
- Entry: <entry point> → <call chain> → <what is built>
- File zone: <modules/directories>; shared: <barrel, router, lockfile, …>
- Scenarios: S-1, S-2 (US-1)
- Seams and tests: <seam from §22>; <which tests the tester writes>
- AC: <observable; fails on the base commit>
- Verification: <commands>
- Size: S | M | L · Risk: low | med | high
- Model: <only for a critical piece: strong high | strong max — why>
- Status: todo
  - T1.1 <what it delivers> — AC: <…>
  - T1.2 …

## Build log
<!-- written by /build only -->
```

The "Slices" list is what goes into Gate 1, one line each. The packages below it are yours and are not signed.

## Slices

- **Tracer bullet**: a narrow path through every layer the behaviour needs (schema, domain, API, UI, tests). Never a horizontal layer ("all the repositories").
- **Demoable**: name each by what you will show, not by what you build. If you cannot say what you will show, it is not a slice.
- **Wired**: reachable from a real entry point via the `Entry:` line. A pure library package is allowed only with `Entry: wired by Pn`.
- **AC fails on the base commit.** An AC that already passes proves nothing.

## W0

Before any feature package, in this order, each only if needed (say "W0: none needed" otherwise):
1. **`check`**: a single command running lint, typecheck, tests, architectural import rules and the domain coverage threshold. Missing or red on base → a package that makes it exist and pass on the untouched code. Fixing someone else's red is reported to the owner, not done silently.
2. **Characterization tests** for brownfield code the feature touches (§15).
3. **Prefactoring**: make the change easy, then make the easy change.
4. **Code spikes**: timeboxed; the result goes to the owner as an escalation that blocks only the dependent packages.
Greenfield: the first slice is a **walking skeleton**, the thinnest end-to-end path through all layers, running, with a working `check` (no separate slice 0).

## Packages

A **package** groups the tasks of one slice (or a few close slices) that share files. A tester writes all of its tests against the frozen domain interfaces and the §21 scenarios; then a coder writes the code. So:
- One package fits one fresh agent context: roughly ≤ 8 files touched.
- Size: XS (1 file) · S (1–2) · M (3–5) · L (5–8) · **XL (8+): split, no exceptions**.
- Split further when it would take more than one session, needs more than 3 AC, spans two independent subsystems, or has "and" in its name.
- **Critical piece** ([models.md](models.md)): give it its own package, as small as it can be, with a `Model:` line, so the stronger model is spent only there.
- **File zone**: modules and directories, plus the named shared files (barrel exports, router, DI wiring, lockfile, migrations folder). No line numbers.

## Waves

A **wave** is a set of packages with no dependency between them and no overlapping file zone; its packages run in parallel worktrees. Waves run in dependency order.
- Two packages touching the same non-shared file → same package, or a dependency edge between them.
- Migrations and shared state changes: sequential, never in parallel packages.
- A contract several packages use: define it in an earlier package (or it is already frozen in §17/§18), then parallelize.
- Riskiest and most uncertain packages as early as dependencies allow.
- **Wide refactor** (one mechanical change fanning across the codebase): expand–contract. Expand (new form beside the old) → migrate call sites in batches, each a package blocked by expand → contract (remove the old form) blocked by every batch.
- The automatic checkpoint at the end of each wave is suite + build green (/build runs it). No human checkpoint between waves.

## Self-quiz

Before writing the gate page, ask yourself what the owner is not asked:
- Is the granularity right: any package too coarse for one agent, or too fine to be worth a handoff?
- Does each package depend only on packages that truly gate it?
- Should any packages merge (shared files) or split (two subsystems)?
- Does every US reach a package through a scenario, and every package reach an entry point?
Fix what the answers expose; do not show the quiz to the owner.
