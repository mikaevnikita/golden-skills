---
name: frontend-ui
description: Rules for user-facing UI code. Use when building or changing UI components, screens or pages, layout and styling, or client-side state, including small visual fixes. Covers component and props shape, where state lives, design-system use, required screen states and responsive behaviour.
---

# Frontend UI

This is a rulebook, not a process. Whatever runs the work (the /build coder, /fix, a small change) decides what gets built; these rules decide how the UI code is shaped. The project wins over this file: its design system, component library, file layout and state tools come first, and the rules here fill the gaps. A brief more specific than this one wins for its own run.

Details: [references/components.md](references/components.md) (composition, container and view, props, state ladder: React examples), [references/look.md](references/look.md) (the AI-aesthetic table, spacing, type, colour, states, responsive: Tailwind examples). Examples are React and Tailwind; the rules are not. Translate them into the project's own framework and styling.

## Before the first line

- **Screen contract.** For a screen, read its **screen design contract** in SPEC §17 (`.scratch/<feature>/SPEC.md`, written by /blueprint): the screen's job, primary action, states, responsive rules, the look it rejects. Build to it; when the code cannot meet it, report it rather than quietly changing it. No SPEC and a new screen → write those five lines in your reply before the code, and build to them.
- **Inventory.** Find what exists: design tokens (theme, CSS variables, Tailwind config), the spacing and type scale, shared components (button, input, card, dialog, skeleton, empty and error states), the state and data-fetching tools in use. Reuse before you write. A new shared component is a decision: say so in one line.
- **Placement.** New files follow the project's structure and naming, whatever they are.

## Components and state

Standard component practice applies (composition over config props, one job (split past ~200 lines or two reasons to change), fetching separate from rendering, props hard to misuse (required means required, no silent fallback), a shared component changed by adding optional props, never by changing what an existing prop means (Hyrum's law), state on the lowest rung of the ladder (a prop passed through more than 3 components that do not use it → compose differently or move it), derived values computed, not stored, remote data in server state only). Read [references/components.md](references/components.md) when shaping a new component's props or deciding where state lives.

## Look

- **Tokens, not literals.** Colours, radii, shadows, font sizes through the project's tokens; spacing from its scale. A hex value or `13px` in a component is a bug unless the project has no tokens, and then you reuse the values already in use.
- **Heading hierarchy.** One page title, then section and subsection in order; no skipped levels; heading styles only on headings.
- **No AI aesthetic.** Purple-indigo palettes, gradients, maximum rounding, heavy shadows, oversized uniform padding, stock card grids, generic hero sections, lorem-ipsum copy: the project's design system or the screen contract decides instead. Table in [references/look.md](references/look.md).
- **Realistic content.** Lay out with plausible text: long names, long numbers, many items, zero items. Placeholder copy hides overflow and wrapping.

## States and widths

Every screen has loading (a skeleton in the content's shape), empty, error and success states, plus permission or partial ones when the data can produce them; examples in [references/look.md](references/look.md). Mobile-first; it must work at 320, 768, 1024 and 1440 px: no horizontal scroll, no clipped text, the primary action reachable.

## Check

- Run the project's own typecheck, lint, tests and build on what you changed. Install nothing to check UI: no test runner, linter, Storybook or browser tool that the project does not already have.
- Rendering in a real browser (console clean, the four states, the four widths, screenshots) and browser or component tests are the `browser-testing` discipline.
- Report what you could not check, in one line: `Not checked: <what> — <why>`.

## Rationalizations

| Thought | Reality |
|---|---|
| "The design isn't final, so the hex value is fine for now" | Tokens are the defaults. A literal is what nobody finds when the palette changes. |
| "Empty and error states can come later" | They are what the user sees first on a new account and on a bad day. They ship with the screen. |
| "We'll make it responsive later" | Retrofitting is several times the work; mobile-first costs nothing up front. |
| "It's only a prototype" | Prototypes ship. |
