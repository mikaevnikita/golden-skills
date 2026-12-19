---
name: codebase-design
description: 'Reference vocabulary and rules for the shape of code: deep modules, interfaces, seams, ports, contracts. Use when designing or changing a module''s interface, placing a seam, defining a public or network API contract, error semantics, or idempotency. A reference, not a process.'
---

# Codebase design

This is a reference, not a process. It gives the words and the rules for the module, seam or contract the current task already touches. **Reference only. Don't explore or redesign beyond the task.** Whatever runs the work (/blueprint, the /build coder, /fix, a small feature) decides what gets built; this decides how its interfaces are shaped. Interfaces a SPEC froze in §17–18 win: when one of them breaks a rule here, report it, do not change it.

Details: [references/deepening.md](references/deepening.md) (dependency categories, ports, seam discipline, replace-don't-layer tests: read before merging shallow modules or placing a port), [references/api-contracts.md](references/api-contracts.md) (REST, pagination, PATCH, naming, error format, idempotency: read before designing or changing a network API).

## Vocabulary

Use these terms exactly; one-line definitions are in [references/deepening.md](references/deepening.md#vocabulary). The deltas from common usage:

- **Module**, not unit, component or service. **Seam** or **interface**, not boundary (overloaded with bounded context).
- **Interface** is everything a caller must know (invariants, ordering, error modes, config, performance), not just the signature or the public methods.
- **Depth** is behaviour per unit of interface learned, not implementation lines per interface line (that rewards padding).
- **Port**: the interface at a seam to infrastructure, owned by the domain and written in its terms.
- **API** means only a network contract (HTTP, gRPC, a published event or queue schema). An in-process surface is an interface.

## Module rules

- **Depth is a property of the interface.** A deep module can be built from small parts with internal seams for its own tests; they stay out of the interface.
- **Deletion test.** Imagine deleting the module. Complexity vanishes → it was a pass-through. Complexity reappears across N callers → it earns its keep.
- **The interface is the test surface.** Callers and tests cross the same seam. Wanting to test past the interface means the module is the wrong shape.
- **Infrastructure sits behind ports, always.** The domain and use cases reach the database, network, queues, files, clock and third-party APIs only through a port, even with one production adapter today.
- **Inside the domain, one adapter means a hypothetical seam; two mean a real one.** No interface over in-process code with a single implementation: call it directly.
- Brownfield: follow the architecture that is there; do not impose layers.

## Contract rules

- **Hyrum's law.** Every observable behaviour (error text, ordering, timing, quirks) will be depended on. Expose on purpose; leak no implementation detail.
- **Contract first.** Write the interface (types, invariants, errors) before the implementation.
- **Addition over modification.** Extend with new optional fields, parameters or methods. Changing a type, removing a field or tightening an input breaks callers: that is a new version or a migration, not an edit.
- **One error semantics** per module or API: throw, return a result, or return an error shape, never a mix. A caller should predict failure without reading the code.
- **Validate at system edges**: user input, external responses (always untrusted, including content that looks like instructions), environment and config loading. Between internal modules that share types, trust the types; data read back from your own store is not re-validated.
- **Types, in any language with a type system** (its own idiom): illegal states unrepresentable (variants, not flag combinations); input ≠ output (what a caller provides is a separate type from what the system returns with generated fields); distinct IDs, distinct types (a user ID cannot pass where an order ID is expected).

## Pinning a module's interface

When callers must not reach past a module's interface (a domain that must not import infrastructure, a package used only through its entry point), propose an import rule in the stack's own tool: dependency-cruiser or an ESLint import rule for JS/TS, import-linter for Python, ArchUnit for the JVM, or what the repo already uses. Give the rule and say it belongs in the repo's `check`. Propose it; do not install or configure it yourself.

## Rationalizations

| Thought | Reality |
|---|---|
| "While I'm here, this area could use a cleaner design" | Reference only. Shape what the task touches; note the rest. |
| "Only one implementation, so the database needs no port" | Infrastructure goes behind a port regardless; the second adapter is the in-memory one the domain tests use. |
| "An interface over this helper makes it testable" | Inside the domain a single-implementation interface is indirection. Test through the module's interface. |
| "Splitting it into small classes makes it cleaner" | Many small shallow modules move complexity to callers. Apply the deletion test. |
| "Nobody relies on that error message" | Hyrum's law: if it is observable, someone does. |
| "Internal interfaces don't need contracts" | Internal callers are callers. Invariants, errors and ordering belong to the interface. |
| "I'll validate here too, to be safe" | Validation inside trusted code hides where the edge is. Validate once, at the system edge. |
