# ADR format

## Repo convention first

Before writing, look for an established convention: existing ADRs, `AGENTS.md`/`CLAUDE.md`, ADR tooling (an `.adr-dir` file, an `adr-tools` or MADR layout). If there is one, match it in full:

- **Location and format**: directory, file extension, markup (Markdown, reStructuredText).
- **Numbering and naming**: continue the existing sequence and filename pattern (`ADR-004-title.rst`, `0004-title.md`); never restart at 1.
- **Sections and statuses**: reuse the project's headings; if it keeps Status lines and superseded ADRs, do the same.

Conflicting evidence (two folders, two schemes): show the owner the conflict and ask which one wins. Do not add another scheme.

## Default (no convention)

`docs/adr/NNNN-slug.md`, created with the first ADR. Number: the highest existing one plus one. A draft written in `.scratch/` gets its number re-checked when it moves to `docs/adr/`, because another branch may have taken it.

```md
# {Short title of the decision}

{1–3 sentences: the context, what was decided, and why.}
```

That is the whole ADR in most cases. No Status, no Date: git has the date, and a status goes stale.

Optional, only when they add real value:
- **Considered Options**: rejected alternatives worth remembering, and the old approach when this ADR replaces one ("we did X, and dropped it, because…").
- **Consequences**: non-obvious downstream effects.

## The bar: all three

1. **Hard to reverse**: changing your mind later costs real time.
2. **Surprising without context**: a future reader looks at the code and asks "why on earth this way?".
3. **A real trade-off**: there were genuine alternatives and one was picked for specific reasons.

Easy to reverse → you will just reverse it. Not surprising → nobody will ask. No alternative → there is nothing to record beyond "we did the obvious thing".

### What qualifies

- **Architectural shape**: "The write model is event-sourced; the read model is projected into Postgres."
- **Integration patterns between contexts**: "Ordering and Billing talk via domain events, not synchronous HTTP."
- **Technology choices with lock-in**: database, message bus, auth provider, deployment target. Not every library: only what would take a quarter to swap.
- **Boundary and scope decisions**: "Customer data is owned by the Customer context; others reference it by ID only." An explicit no is as valuable as a yes.
- **Deliberate deviations from the obvious path**: "Manual SQL instead of an ORM because X." These stop the next engineer from "fixing" something deliberate.
- **Constraints the code does not show**: "No AWS because of compliance." "Responses under 200 ms because of the partner contract."
- **Non-obvious rejections**: GraphQL considered and REST picked for subtle reasons; otherwise someone suggests GraphQL again in six months.

## The chat line

After writing an ADR (or moving a draft into `docs/adr/`), post one line:

```
ADR-0007: Invoices numbered per legal entity, not globally — hard to reverse (numbers are printed on issued invoices), chose per-entity over one global sequence
```

## When a decision changes

The code says *what*; the ADR says *why*. When a new decision contradicts an ADR:

1. Say it in chat: "Contradicts ADR-0007 (global invoice numbering), because…".
2. Write a new ADR for the new decision; list the old approach under Considered Options.
3. Delete the old ADR (git keeps it), unless the repo's convention marks it superseded instead.

An existing ADR that fails the bar, or that the code has already moved on from: report it with the evidence (the drift check, the commit) and delete or replace it on the owner's word.
