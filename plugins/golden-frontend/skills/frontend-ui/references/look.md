# Look, states, responsive: examples

Examples in Tailwind. The project's tokens and scale win; the values below only show the shape.

## The AI aesthetic

Models fall back to the same visual defaults, so generated UIs look alike and unrelated to the product.

| AI default | Why it is a problem | Instead |
|---|---|---|
| Purple or indigo everything | Every app looks identical and none looks like this product | The project's palette |
| Gradients on surfaces and buttons | Visual noise; clashes with most design systems | Flat, or the system's own subtle gradient |
| Maximum rounding (`rounded-2xl` on everything) | Ignores the hierarchy of radii a real design has | The system's radius per element |
| Generic hero section | Template layout with no tie to the content or the user's task | Content first: the screen's job and primary action |
| Lorem ipsum or "Item 1, Item 2" | Hides wrapping, overflow and length problems | Realistic content, including long and empty cases |
| Oversized equal padding everywhere | Flattens hierarchy, wastes the screen | The spacing scale, tighter inside groups than between them |
| A grid of identical cards | Ignores priority and scanning order | Layout driven by what matters most |
| Heavy layered shadows | Competes with content, slow on weak devices | Subtle or none, unless the system says so |

## Tokens and scale

```tsx
// Literals: nobody finds them when the palette changes
<div style={{ color: '#6b21a8', padding: 13, marginTop: '2.3rem' }} />

// Tokens and scale
<div className="text-primary bg-surface p-4 mt-8 border-default" />
```

If the project has no tokens, reuse the values already in use rather than adding new ones, and say in one line that tokens are missing.

## Headings

```
h1  page title, one per page
h2  section
h3  subsection
```

No skipping from h1 to h3; no `<h3>` used for its size on a non-heading.

## The four states

```tsx
// Loading: a skeleton in the shape of the content
function TaskListSkeleton() {
  return (
    <div className="space-y-3" aria-busy="true">
      {Array.from({ length: 3 }).map((_, i) => (
        <div key={i} className="h-12 animate-pulse rounded bg-muted" />
      ))}
    </div>
  );
}

// Empty: what is missing and the next action
function NoTasks({ onCreate }: { onCreate: () => void }) {
  return (
    <div className="py-12 text-center">
      <h3 className="text-sm font-medium">No tasks yet</h3>
      <p className="mt-1 text-sm text-muted">Create one to get started.</p>
      <Button className="mt-4" onClick={onCreate}>Create task</Button>
    </div>
  );
}

// Error: what failed and a way forward
function LoadError({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="py-12 text-center">
      <p className="text-sm">Could not load tasks.</p>
      <Button className="mt-4" variant="secondary" onClick={onRetry}>Try again</Button>
    </div>
  );
}
```

## Mobile-first

```tsx
<div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
```

Base classes are the phone layout; each breakpoint prefix widens it. Check at 320, 768, 1024 and 1440 px: no horizontal scroll, no clipped or overlapping text, the primary action visible without hunting. Long words and numbers need `min-w-0`, `truncate` or `break-words` inside flex and grid children.
