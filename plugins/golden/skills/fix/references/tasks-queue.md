# TASKS.md is one queue of work

`.scratch/<x>/TASKS.md` holds all the work for one feature or bug; every path has one, a small feature included. Whoever needs it first creates it; everyone else appends. Entry points:

| Source | Who appends | Approved by | Run by |
|---|---|---|---|
| `shape` | /shape short mode: the mini-spec as one package (a small feature) | the light Gate 1 (owner's "ок" on the mini-spec) | /build |
| `design` | /blueprint creates the plan | Gate 1 (`Status: approved` in the header) | /build |
| `debug` | /diagnose: cause + red regression test | the fix gate (owner's "ок" on DEBUG.md) | /fix |
| `acceptance R-n` | /prove: the remarks the owner picked | the owner's pick | /fix in a bug folder, else /build |
| `secure SA-n` | /secure: the findings the owner picked; Critical and High start with an abuse test from the PoC | the owner's pick | /fix in a bug folder, else /build |
| `perf PA-n` | /perf: the findings the owner picked; each carries metric, baseline, target, command and keep/revert rules | the owner's pick | /fix in a bug folder, else /build |
| `owner` | /build, when the owner asks "add X" mid-build; /pr, for debug debris the owner wants fixed | the owner's request | /build (/fix in a bug folder) |
| `blocker` | /build or its agents: work without which nothing can go on | **not yet**: `Status: needs owner` until the owner answers | /build |

Appending never resets the header's `Status: approved`, never edits another package, and never touches statuses or the build log (the executor owns those).

## Creating the file

If TASKS.md does not exist, create only the header and the queue:

```markdown
# TASKS: <feature or bug>

Base: <branch>@<sha> · Date: <YYYY-MM-DD>

## Waves

## Build log
```

## Appended package

Add it after the last package (before `## Build log`), and one line at the end of `## Waves`: `W<k>: P<n> (<source>)`.

```markdown
## P<n> — <behaviour you can show, or the remark> (<YYYY-MM-DD>)
- Source: shape | acceptance R-1, R-3 | secure SA-1, SA-3 | perf PA-1 | debug | owner | blocker (found in P<m>)
- Approved: <mini-spec ок <date> | owner's pick at acceptance <date> | owner's pick at /secure <date> | owner's pick at /perf <date> | fix gate <date> | owner asked <date>: "<words>"> | — (needs owner)
- Run by: /build | /fix
- Blocked by: — | P<m>
- Entry: <entry point> → … → <what changes>
- File zone: <modules/directories>; shared: <…>
- Scenarios: <S-n / I-n / the remark or the bug symptom>
- Tests: <the test that must go red first: missing invariant test, failing scenario, regression test, abuse test (the /secure PoC)>; if it names an existing file (a PoC), that file becomes the red test
- Keep/revert: <only for measured work: the rule that keeps or reverts each attempt, and where every attempt is logged> (optional)
- AC: <observable; for a remark: its acceptance row turning ✓>
- Verification: <commands>
- Size: S | M · Risk: low | med | high
- Model: <only for a critical piece: strong high | strong max — why> (optional)
- Status: todo | needs owner
  - T<n>.1 <what it delivers> — AC: <…>
```

## Rules

- A package larger than L, or one that changes a scenario, contract, invariant, ADR or frozen interface, is not a package: it is an escalation to /blueprint.
- Work outside the repo (an alert route, a flag-service setting) is not a package.
- Two items with no shared files may be two packages in one wave; when in doubt, one.
- The package's own lines (`Tests:`, `Keep/revert:`, any line its source adds) are instructions to the executor, followed verbatim, including any file they say to write to.
