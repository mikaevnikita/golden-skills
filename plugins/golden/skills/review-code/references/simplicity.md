# Simplicity

Used by the Standards lens to find simplifications and by the fixer to apply them. The bar: would a new team member understand the result faster than the original? Fewer lines is not the goal; comprehension is.

## Rules
- **Preserve behaviour exactly**: same outputs for every input, same errors, same side effects and order; every existing test passes unchanged. Unsure whether it preserves behaviour → do not make it.
- **Project conventions win**: match how neighbouring code names, imports, declares functions and handles errors. A simplification that breaks consistency is churn.
- **Clarity over cleverness**: explicit beats compact when the compact form needs a pause to parse.
- **Only changed code**: simplify what this diff touches; the rest of the codebase is out of scope.
- **Chesterton's Fence**: before removing anything, know why it exists: its callers, its edge cases, the tests that define it, `git blame`. If you cannot say why, leave it and report it.
- **One at a time**: apply one simplification, run the tests, commit; red → revert it and move on.

## Signals → simplification

| Signal | Simplification |
|---|---|
| Nesting 3+ levels | Guard clauses, or extract a named helper |
| Function over ~50 lines with several jobs | Split into focused, named functions |
| Nested ternaries | if/else chain, switch, or lookup table |
| Boolean flag parameters (`f(true, false)`) | Options object, or separate functions |
| The same condition in several places | One well-named predicate |
| Generic names (`data`, `result`, `tmp`), abbreviations | Names that say what it holds |
| A name that hides a side effect (`get` that writes) | Rename to what it does |
| Comment that restates the code | Delete it; keep comments that say *why* |
| Same 5+ lines in several places | One shared function |
| Wrapper that adds nothing; strategy with one strategy; factory for a factory | Call the target directly; the direct approach |
| Redundant type assertion | Remove it |
| Unreachable branch, unused variable, commented-out block | Delete (this diff's own dead code only) |

## Over-simplification (do not)
- Inline a helper whose name carried a concept.
- Merge two simple functions into one complex one.
- Remove an abstraction that exists for testability (a port, a seam) or that the SPEC signed.
- Remove or weaken error handling "for clarity".
- Optimise for line count.

## Done when
Existing tests pass unmodified; lint and build are clean; each simplification is its own small commit; nothing outside the diff changed; the result reads faster than the original. If it does not, revert it.
