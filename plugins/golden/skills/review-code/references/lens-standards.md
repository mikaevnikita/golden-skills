# Lens: Standards

Question: **is it built right, by this repo's rules?** Three layers, in this order of authority:

1. **The repo's documented standards**: `CODING_STANDARDS.md` (mandatory when it exists), the root `REVIEW.md` (reviewer rules), `CONTRIBUTING.md`, the house rules in `AGENTS.md`/`CLAUDE.md`, `GLOSSARY.md` terms, ADRs. A breach of a written rule can be a hard finding; cite the file and the rule's words.
2. **The smell baseline** below: always judgement calls ("possible Feature Envy").
3. **Structure and simplicity**: the structural remedies below and [simplicity.md](simplicity.md).

**The repo overrides.** Where a documented standard endorses what the baseline would flag, drop the smell. **Skip whatever tooling already enforces** (the linter, formatter, typechecker and import rules in `check`); their output is in the check files.

## Smell baseline (Fowler, *Refactoring* ch. 3)

Each reads *what it is* → *how to fix*. Name the smell and quote the hunk.

- **Mysterious Name**: a function, variable or type whose name does not say what it does or holds; or a domain word that is not the `GLOSSARY.md` term. → Rename; if no honest name comes, the design is murky.
- **Duplicated Code**: the same logic shape in more than one hunk or file of the change, or a near-copy of an existing helper. → Extract the shared shape, or call the canonical helper.
- **Feature Envy**: a method that reaches into another object's data more than its own. → Move it onto the data it envies.
- **Data Clumps**: the same few fields or parameters keep travelling together. → Bundle them into one type.
- **Primitive Obsession**: a primitive or string standing in for a domain concept. → Give the concept its own small type.
- **Repeated Switches**: the same `switch`/`if` cascade on the same type recurs. → Polymorphism, or one map both sites share.
- **Shotgun Surgery**: one logical change forces scattered edits across many files. → Gather what changes together into one module.
- **Divergent Change**: one file or module edited for several unrelated reasons. → Split so each changes for one reason.
- **Speculative Generality**: abstractions, parameters or hooks for needs the SPEC does not have. → Delete; inline until a real need shows.
- **Message Chains**: `a.b().c().d()` navigation the caller should not depend on. → Hide the walk behind one method.
- **Middle Man**: a class or function that mostly delegates onward. → Cut it; call the real target.
- **Refused Bequest**: a subclass or implementer that ignores most of what it inherits. → Composition instead of inheritance.

## Structure

Propose the move, not just the problem:
- A chain of conditionals → a typed model or an explicit dispatcher.
- Duplicate branches → one clearer flow.
- Orchestration tangled with business logic → separate them.
- Feature-specific logic in a shared module → move it to the module that owns the concept.
- A bespoke near-duplicate → reuse the canonical helper.
- Gratuitous `any`/`unknown`/optional/casts, or a **silent fallback** hiding an unclear invariant → make the type boundary explicit; downstream branching often disappears.
- A pass-through wrapper → delete it.
- A new conditional bolted onto an unrelated flow → its own helper, state or policy.
- A change that grows an already large file (around 1000 lines) → extract first, then add.

Ask of every refactor in the diff: **does it reduce complexity or only relocate it?** Count the concepts a reader must hold; prefer the version where branches, modes or layers disappear.

## Dead code
List code that this diff made unreachable or unused, and code it added that nothing calls (no-op variables, shims, commented-out blocks, debug output, `// removed` notes). Say for each whether it was **introduced by this diff** (the fixer deletes it) or **already dead at the base** (listed only, under Pre-existing).

## Labels
A written repo rule broken: Required (Nit when the rule itself is cosmetic). A smell or simplicity finding: Optional and `judgement call`, raised to Required only when the change actively makes structure worse: complexity relocated rather than reduced, a large file grown without decomposition, feature logic put in a shared module, a near-duplicate of a canonical helper, a silent fallback over an unclear invariant.
