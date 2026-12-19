# Lens: Accessibility (triggered)

Runs only when the diff touches UI (markup, components, styles). A diff-level pass; the frontend-ui skill, if installed, goes deeper.

Question: **can everyone use the UI this diff adds or changes?** WCAG 2.2 AA is the bar. Map every finding to a Success Criterion (SC); a finding that maps to none is a recommendation, labelled Optional. Check the screen design contract in SPEC §17 (states: loading, empty, error, success) as well.

## Honesty
Reading code cannot confirm what a screen reader announces or what contrast renders. Findings that depend on assistive-technology behaviour are tagged `manual` with the browser and screen reader pair to test and the expected result; never report them as verified. If the check outputs include an automated scan (axe, pa11y, Lighthouse), cite it.

## Checklist
1. **Keyboard** (2.1.1, 2.1.2, 2.4.3, 2.4.7): every interactive element reachable by Tab in a logical order; visible focus; no traps; custom widgets support Enter, Escape, arrows; dialogs trap focus while open and return it on close; no `tabindex > 0`; no `outline: none` without a replacement.
2. **Semantics and names** (1.1.1, 1.3.1, 4.1.2): native `<button>` and `<a>`, not clickable `<div>`/`<span>`; images have `alt` (`alt=""` when decorative); icon-only buttons have an accessible name; one `<h1>`, no skipped heading levels; landmarks labelled; ARIA roles, states and properties correct and not redundant.
3. **Forms and errors** (1.3.1, 3.3.1, 3.3.2, 1.3.5): every input has a visible label (a placeholder is not one); required fields marked by more than colour; errors specific, visible and tied to the field (`aria-describedby`); a submit error summary that takes focus; `autocomplete` on known fields.
4. **Dynamic content** (4.1.3): status messages, errors and loaded content announced through live regions; empty and loading states meaningful, not blank.
5. **Colour and contrast** (1.4.1, 1.4.3, 1.4.11): text ≥ 4.5:1 (large text ≥ 3:1); UI components ≥ 3:1; colour never the only carrier of meaning; disabled states distinguishable by more than opacity.
6. **Layout and motion** (1.4.4, 1.4.10, 2.3.1, 2.5.8): usable at 200% zoom and narrow widths; no fixed pixel sizes that break it; touch targets ≥ 24×24 CSS px; nothing flashes more than 3 times per second; motion reduced under `prefers-reduced-motion`.
7. **Page**: `lang` declared; descriptive `<title>`; link text meaningful out of context.

## Labels
Blocks a core task for keyboard or screen-reader users (keyboard trap, unlabeled required field, unreachable primary action): Critical. Content hard or impossible to access (low contrast on body text, missing alt on informative images, no heading structure): Required. Confusion or extra effort: Optional. Best-practice gaps: Nit.
