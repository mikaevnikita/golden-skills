# `frontend-ui`

> Package: `golden-frontend`  ·  Invocation: discipline (agent loads it)

A rulebook for user-facing UI code: component and props shape, where state lives, use of the design system, required screen states and responsive behaviour. It is not a process. Whatever runs the work (the /build coder, /fix, a small visual change) decides what gets built; this skill decides how the UI code is shaped, on any path. The project's design system, component library, file layout and state tools win over these rules, and a more specific brief wins for its own run.

## When to use

The agent loads it by its description when:

- building a new screen, page or component;
- changing layout, styling or client-side state;
- making a small visual fix;
- implementing a screen design contract from SPEC §17.

**Not for:** checking the result in a real browser or writing component and E2E tests (`browser-testing`); behaviour testable below the UI (`tdd`); accessibility audits (not covered by this set).

## How it works

1. **Screen contract.** For a screen, the agent reads its design contract in SPEC §17 of `.scratch/<feature>/SPEC.md` (job, primary action, states, responsive rules, the look it rejects) and builds to it; if the code cannot meet it, it reports that rather than changing it. No SPEC and a new screen: it writes those five lines in its reply before the code.
2. **Inventory.** It finds tokens, the spacing and type scale, shared components and state tools, and reuses before writing. A new shared component is stated as a decision in one line. New files follow the project's structure.
3. **Components and state.** Composition over config props, one job per component, fetching separate from rendering, props that are hard to misuse, state on the lowest rung of the ladder, remote data only in server state. A shared component changes by adding optional props, never by changing what an existing prop means (Hyrum's law).
4. **Look.** Tokens, not literals: a hex value or `13px` in a component is a bug unless the project has no tokens. Headings in order without skipped levels. No "AI aesthetic" (purple gradients, maximum rounding, heavy shadows, stock card grids, lorem ipsum). Layout is tried with realistic content: long names, many items, zero items.
5. **States and widths.** Every screen has loading (a skeleton in the content's shape), empty, error and success, plus permission or partial states when the data allows. Mobile-first, working at 320, 768, 1024 and 1440 px.
6. **Check.** The project's own typecheck, lint, tests and build; nothing is installed. Anything unchecked is reported as `Not checked: <what> — <why>`. Rendering in a browser belongs to `browser-testing`.

## Inputs and outputs

| Reads | Writes |
|---|---|
| SPEC §17 screen contract if present; the project's tokens, shared components and state tools | UI code; the five-line screen contract in the reply when there is no SPEC; `Not checked:` lines |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | — | — |
| Addy Osmani | `frontend-ui-engineering` | Component patterns, the state-management ladder, design-system adherence (tokens, spacing, typography), the AI-aesthetic table, loading/empty/error states, the four breakpoints, the design contract before code (from reference-led UI), verify with what the project has |
| Addy Osmani | `api-and-interface-design` | Props that are hard to misuse; Hyrum's law applied to shared component props (add optional props, never change an existing one's meaning) |

**Changed or left out:**
- Accessibility sections (WCAG, keyboard, ARIA, focus) not taken: not needed for the owner's projects.
- No fixed component file structure: the project's layout wins.
- The reference-catalogue search was dropped; the screen contract lives in SPEC §17, written by /blueprint.
- Textbook component and state material moved to `references/`; examples are React and Tailwind, the rules are framework-neutral.

## See also

- `browser-testing` — seeing and testing the UI in a real browser.
- /blueprint — writes the screen design contract in SPEC §17.
- /build — the work that loads this discipline.
