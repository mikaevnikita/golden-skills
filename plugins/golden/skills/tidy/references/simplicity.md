# Simplicity

What counts as a simplification and what does not. The bar: would a new team member understand the result faster than the original? Fewer lines is not the goal. Faster understanding is.

## Rules
- **Preserve behaviour exactly**: the same output for every input, the same errors, the same side effects in the same order, and every existing test passes unchanged. If you are not sure a change preserves behaviour, do not make it.
- **Project conventions win**: match how the neighbouring code names things, imports, declares functions, annotates types and handles errors. A simplification that breaks consistency is churn.
- **Clarity over cleverness**: explicit beats compact when the compact form takes a pause to parse.
- **Stay in scope**: the diff's hunks, or the candidates the owner picked. Leave everything else alone.
- **Chesterton's Fence**: before you remove anything, know why it exists: its callers, its edge cases, the tests that define it, `git blame`. If you cannot say why it is there, leave it and report it.
- **One at a time**: one simplification, run the tests, commit. If they go red, revert and move on.
- **Not for performance-critical code** when the simpler form would be measurably slower; report it instead.

## Signals → simplification

| Signal | Simplification |
|---|---|
| Nesting 3+ levels | Guard clauses, or extract a named helper |
| Function over ~50 lines with several jobs | Split into focused, named functions |
| Nested ternaries | if/else chain, switch, or lookup table |
| Boolean flag parameters (`f(true, false)`) | Options object, or separate functions |
| The same condition in several places | One well-named predicate |
| Generic names (`data`, `result`, `tmp`) and abbreviations (`usr`, `cfg`) | Names that say what the value holds (universal ones like `id`, `url` stay) |
| A name that hides a side effect (`get` that writes) | Rename it to what it does |
| Comment that restates the code | Delete it. Keep comments that say *why* |
| The same 5+ lines in several places | One shared function |
| Wrapper that adds nothing; strategy with one strategy; factory for a factory | Call the target directly; the direct approach |
| `return await` in a plain pass-through; `if (x) return true; return false` | Return the promise or the expression |
| Manual loop that builds a filtered or mapped collection | The language's filter/map/comprehension, if the project uses them |
| Redundant type assertion | Remove it |
| Unreachable branch, unused variable or import, commented-out block | Delete it, after confirming it is truly dead |

**Judgement calls**: report these and do not apply them. Prop drilling, a missing domain concept, or a module boundary in the wrong place is a design question, not a local cleanup.

## Over-simplification (do not)
- Inline a helper whose name carried a concept.
- Merge two simple functions into one complex one.
- Remove an abstraction that exists for testability (a port, a seam) or that a signed spec or ADR fixed.
- Remove or weaken error handling "for clarity".
- Optimise for line count.
- Keep a speculative abstraction "because it might be useful later". Unused now means complexity now. You may report it.

## Done when
Existing tests pass unmodified; lint, typecheck and build are clean with no new warnings; each simplification is its own small commit; nothing outside the scope changed; the result reads faster than the original. If it does not, revert it.
