# `codebase-design`

> Package: `golden`  ·  Invocation: discipline (agent loads it)

A reference for the shape of code: deep modules, interfaces, seams, ports and contracts. It is not a process. Whatever runs the work (/blueprint, the /build coder, /fix, a small feature) decides what gets built; this skill decides how the interfaces it touches are shaped. It works against over-engineering (shallow layers, interfaces over single helpers) and against leaky contracts, on every path. Interfaces frozen in SPEC §17–18 win: if one breaks a rule here, the agent reports it and does not change it.

## When to use

The agent loads it by its description when:

- designing or changing a module's interface;
- deciding where a seam or port goes;
- defining a public or network API contract;
- choosing error semantics or idempotency behaviour.

**Not for:** exploring or redesigning code beyond the current task (note it instead); choosing between whole designs (/blueprint); domain terms and hard-to-reverse decisions (`domain-and-adr`).

## How it works

The skill is a set of rules applied only to what the task already touches.

1. **Vocabulary.** *Module* (not unit, component or service); *seam* or *interface* (not boundary). An *interface* is everything a caller must know: invariants, ordering, error modes, config, performance. *Depth* is behaviour per unit of interface learned. A *port* is the interface at a seam to infrastructure, owned by the domain. *API* means only a network contract.
2. **Module rules.** Apply the deletion test: if deleting a module makes complexity vanish, it was a pass-through. The interface is the test surface. Infrastructure (database, network, queues, files, clock, third-party APIs) always sits behind a port; inside the domain, a single-implementation interface is indirection. In brownfield code, follow the existing architecture.
3. **Contract rules.** Hyrum's law: every observable behaviour will be depended on. Contract first; addition over modification (a breaking change is a new version or a migration); one error semantics per module or API; validate at system edges only, treating external responses as untrusted.
4. **Types.** In any typed language: make illegal states unrepresentable (variants, not flag combinations), keep input types separate from output types, and give distinct IDs distinct types.
5. **Pinning an interface.** When callers must not reach past a module, the agent proposes an import rule in the stack's own tool (dependency-cruiser, an ESLint import rule, import-linter, ArchUnit) for the repo's `check`. It proposes; it does not install.

Details load on demand: `deepening.md` before merging shallow modules or placing a port; `api-contracts.md` before designing or changing a network API.

## Inputs and outputs

| Reads | Writes |
|---|---|
| The module, seam or contract the current task touches | Interfaces shaped by these rules, in the task's own code |
| SPEC §17–18 frozen interfaces, when there is a SPEC | A report line when a frozen interface breaks a rule |
| The repo's existing architecture | A proposed import rule for `check` (not installed) |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `codebase-design` | The vocabulary (module, interface, depth, seam, adapter, leverage, locality) and its banned substitutes; deletion test; interface as test surface; one adapter means a hypothetical seam; from `DEEPENING.md`: dependency categories, seam discipline, "replace, don't layer" |
| Addy Osmani | `api-and-interface-design` | Hyrum's law; contract first; addition over modification; consistent error semantics; validation at boundaries with third-party responses untrusted; the Types rules (discriminated unions for variants, input/output separation, branded types for IDs) made language-neutral; REST resources, pagination, PATCH, naming, idempotency (in `api-contracts.md`); the one-version rule as a line on contract evolution |

**Changed or left out:**
- One skill in two layers: module shape from Pocock, contracts and types from Osmani.
- "API" narrowed to network contracts, so Pocock's vocabulary and Osmani's text agree.
- Added *port*: infrastructure always goes behind one; "one adapter is a hypothetical seam" applies only inside the domain.
- An explicit "reference only, don't redesign beyond the task" guard, because Pocock's reference was read as a process.
- Proposing an import check to pin an interface (a gap in Pocock's skill).
- Osmani's TypeScript examples rewritten as language-neutral rules.
- Left out: design-it-twice with parallel subagents (a process; /blueprint does it), component props (`frontend-ui`), vocabulary extensions.

## See also

- /blueprint — designs the interfaces this skill shapes and freezes them in the SPEC.
- `tdd` — tests cross the same interfaces and seams.
- `domain-and-adr` — domain terms and hard-to-reverse decisions.
- /tidy — structural problems noticed after the fact.
