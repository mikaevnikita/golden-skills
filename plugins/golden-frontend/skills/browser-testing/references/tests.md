# Component and E2E tests

Patterns for the two browser-side test kinds. The project's own runner, libraries and file layout win; the examples use React Testing Library and Playwright because they are common, and the rules carry to Vue Testing Library, Svelte, Cypress and the rest.

## Which kind

```
A rule, calculation, formatting, validation      → plain function, tdd (small)
What a component renders for props and data,
  what an interaction does, its states           → component test (seconds; drives red → green)
A key scenario across pages, real routing,
  real backend or a contract-faithful fake       → browser E2E (one per key scenario, after the faster seam is green)
How it looks at a width                          → screenshot in the browser, checked by eye (see devtools.md)
```

The order matters. A component test can fail for the right reason before the code exists (a stub component, the assertion on the literal). An E2E test against a page that does not exist yet fails on navigation or a locator timeout, which is the wrong red: it says "nothing here", not "this behaviour is missing".

## Component tests

```tsx
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';

test('submits the entered title (S-3)', async () => {
  const onSubmit = vi.fn();               // a callback prop is the component's own edge
  render(<TaskForm onSubmit={onSubmit} />);

  await userEvent.type(screen.getByRole('textbox', { name: /title/i }), 'Buy groceries');
  await userEvent.click(screen.getByRole('button', { name: /create/i }));

  expect(onSubmit).toHaveBeenCalledWith({ title: 'Buy groceries' });
});

test('shows "Title is required" for an empty title (S-4)', async () => {
  render(<TaskForm onSubmit={vi.fn()} />);
  await userEvent.click(screen.getByRole('button', { name: /create/i }));
  expect(await screen.findByText('Title is required')).toBeVisible();
});
```

- Interact the way a user does (`userEvent` over synthetic `fireEvent` where the library offers it).
- Assert the observable outcome: text, visibility, enabled state, the callback called with the payload, the request sent. Internal state, hook return values and class names are implementation.
- Each state the screen contract lists (loading, empty, error, success) is one test, driven by what the network edge returns.
- Data loading: double the HTTP layer (a request-mocking library or the project's fake server) with responses from the API contract, not the project's own data hooks or stores. Render with the real providers the app uses (router, query client, theme), through one shared test helper.
- Every test starts from a fresh render and fresh doubles; no state shared across tests.

## Browser E2E

```ts
import { test, expect } from '@playwright/test';

test('a new task can be created and completed (S-1)', async ({ page }) => {
  await page.goto('/tasks');

  await page.getByRole('button', { name: 'New task' }).click();
  await page.getByRole('textbox', { name: 'Title' }).fill('Buy groceries');
  await page.getByRole('button', { name: 'Create' }).click();

  const task = page.getByRole('listitem').filter({ hasText: 'Buy groceries' });
  await expect(task).toBeVisible();

  await task.getByRole('checkbox').check();
  await expect(page.getByRole('region', { name: 'Completed' })).toContainText('Buy groceries');
});
```

- **One per key scenario**, named with its `S-n`; the critical path only. Edge cases and error variants belong at the faster seams.
- **Web-first assertions** (`expect(locator).toBeVisible()`, `toHaveText`, `toHaveURL`) retry until the condition holds. Never `waitForTimeout`; wait for a response (`page.waitForResponse`) or a visible state.
- **Auth once**: log in through the UI in one setup step, save the storage state, reuse it. Test accounts come from the local environment, never real credentials.
- **Data**: each test creates what it needs (through the API or a seed command) with unique names, so tests run in parallel and in any order. No dependence on what another test left behind.
- **Backend**: the real local backend where the scenario is about the whole flow. A third party at the edge (payments, email, maps) is intercepted with `page.route` and a response from its contract or a recording.
- **Diagnose before rerunning**: on failure read the trace, screenshot and console the runner saved. Turn on traces on first retry in the project config if the owner agrees; do not raise retries to hide a flake.

## Flakiness

| Symptom | Usual cause | Fix |
|---|---|---|
| passes alone, fails in the suite | shared data or state between tests | unique data per test, fresh context |
| fails on CI only | timing, viewport, fonts, timezone, locale | wait on conditions; pin viewport, timezone and locale in config |
| element "not found" sometimes | asserted before the request finished | wait for the response or the visible result |
| clicked the wrong thing | a locator matching several elements | narrow by role and name, or filter within a region |
| different result each run | real clock, random data, animation | fake the clock at the edge, seed the data, disable animations in tests |

## The CLI fallback

With no browser tool, `scripts/browser-probe.mjs` opens one URL headless in a fresh context and saves what a browser tool would show: console messages, page errors, failed and non-2xx requests, a full-page screenshot. Copy it into `.scratch/` (so it resolves the project's own Playwright), start the app, then:

```
node .scratch/browser-probe.mjs http://localhost:3000/tasks .scratch/probe --width 1280
```

For an interaction, write a throwaway script next to it that does the steps with locators and prints what it sees; delete it or keep it in `.scratch/` as the debug loop. If Playwright is missing or its browsers are not installed, stop at "Which browser" step 3: ask, or report `not checked in a browser`.
