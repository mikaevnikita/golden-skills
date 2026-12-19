# Design it twice

Use when the shape of a domain interface or contract is genuinely contested: several plausible shapes, and the choice decides how callers and tests look. Your first idea is rarely the best one (Ousterhout).

## 1. Frame the problem

Write a short, owner-facing explanation: the constraints any interface must meet, the dependencies it relies on and their category (§17), and a rough code sketch that makes the constraints concrete. It is not a proposal. Post it, then go straight on.

## 2. Generate radically different designs

With subagents available, start 3 in parallel, each with a fresh context and a separate technical brief (paths, coupling, dependency category, what sits behind the seam, `GLOSSARY.md` terms). Give each a different constraint:
- Minimize the interface: 1–3 entry points, maximum behaviour per entry point.
- Optimize for the most common caller: the default case is trivial.
- Maximize flexibility: many use cases and extension points.
- (If relevant) Design around ports and adapters for the cross-seam dependencies.

Without subagents, write the designs yourself one after another, finishing each before starting the next, under the same constraints.

Each design gives: the interface (types, methods, invariants, ordering, errors), a usage example from a caller, what the implementation hides, the dependency strategy and adapters, trade-offs.

## 3. Compare and recommend

Present the designs one at a time, then compare them in prose by **depth** (behaviour per unit of interface), **locality** (where future change concentrates) and **seam placement** (what the tests can reach). Then recommend one, or a hybrid, and say why. Be opinionated. The owner's pick is a round answer: log it in §13 and write the interface into §17.
