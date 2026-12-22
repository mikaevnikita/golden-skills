# docs/capability-map.md

The map's result for greenfield and other product builds, committed to the repo. It is read by /shape and /blueprint for every module; its constraints bind /blueprint. It says **what and in which order**, never **how**: no stack, architecture, API or schema.

## Template

```markdown
# Capability map: <initiative>
Status: draft | approved <date>
Destination: <one line, from map.md>

## Scope
V1: <what ships, one line per capability>
Out of scope: <one line each, with why>

## Constraints
<!-- requirement-level only: each with its number or observable condition and its source -->
- C-1 <e.g. personal data stays in the EU> — <source: ticket name, or ADR-NNNN>
- C-2 <e.g. ≤ 5k active tenants in year one; hosting budget ≤ €300/month> — <source>
- Given (brownfield): <the existing stack and systems that the build must live with>

## Modules
| Module id | Responsibility | Depends on |
|---|---|---|
| identity | Accounts, roles, sign-in | — |
| billing | Plans, invoices, payments | identity |
| notifications | Email and webhook fan-out | identity |
| reporting | Usage dashboards | billing, notifications |

Build order: identity → billing, notifications → reporting

## Product decisions
<!-- the gist of each decision the modules rest on; detail stays in the ADRs -->
- <decision> — <ADR-NNNN or "below ADR threshold">

## For /blueprint
- <technical question surfaced on the map, with where it came from>
```

## Rules

- **Stable module ids**: kebab-case, chosen once, never renamed. Each module's `.scratch/<feature>/` and SPEC name it by its id.
- **Dependency direction, no cycles.** If two modules each need the other, they are one module.
- **Interfaces at the boundary** are recorded only as "depends on"; the contract itself is /blueprint's work in the provider module.
- A module is **independently testable**: its acceptance criteria can ship and be verified without the modules after it.
- **Each module is an epic**: it goes through /shape → /blueprint on its own, in build order.
- **The foundation** (stack, architecture, quality bar, walking skeleton) is not a module: on greenfield, the first epic's /blueprint decides it, and its Gate 1 is the foundation gate.
- Every line traces to a resolved ticket or an ADR. A line you cannot trace is a guess: take it back to a ticket or out.
- Brownfield: existing modules that the effort touches appear in the table, marked `(exists)`.
- A change after approval: a `Revisit:` ticket on the map, then the file is edited and re-approved; `Status` drops to `draft` until then.

## The short gate on the map

Posted in chat, one screen:

```
**<initiative>**: capability map
Destination: <one line>
Modules (name — responsibility — depends on):
- identity — accounts, roles, sign-in — —
- billing — plans, invoices, payments — identity
Build order: identity → billing, notifications → reporting
Constraints: <one line each, in words>
Out of scope: <one line each>
Decisions to record: <decision>, because <why>; instead of <alternative>
Where I'm unsure: <the weakest boundary or ordering call, and why>
Left for the technical design: <count> questions
```

Then ask for approval through the question tool.

The owner checks boundaries, dependency direction and build order. Getting the map wrong is expensive; reviewing these lines is not.
