# GLOSSARY.md format

## Structure

```md
# {Context name}

{One or two sentences: what this context is and why it exists.}

## Language

**Order**:
A request by a **Customer** to buy one or more products, placed at checkout.
_Avoid_: Purchase, transaction

**Invoice**:
A request for payment for an **Order**, sent to its **Customer** after delivery.
_Avoid_: Bill, payment request

**Customer**:
A person or organization that places an **Order**.
_Avoid_: Client, buyer, account
```

A new file starts with the heading, the description, `## Language` and the terms of the current work. Nothing else.

## Rules

- **Be opinionated.** Several words for one concept: pick the best, list the rest under `_Avoid_`. Code, tests, SPECs and tickets use the canonical term only.
- **What it is, not what it does.** One or two sentences. No fields, flows, states, rules or edge cases.
- **Bold other terms** inside a definition (`**Order**`); the sentence says how the two relate.
- **Group under subheadings** when natural clusters appear; a flat list is fine otherwise.
- **Edit in place.** A changed meaning replaces the old definition; the old word moves to `_Avoid_` if people still say it.
- **Delete** a term nothing uses any more, or one that turned out to be a general concept.

## Stop-list: never in the glossary

| It is… | It goes to |
|---|---|
| An implementation detail (table, column, class, endpoint, library, algorithm) | the code |
| A decision and its reason ("we use event sourcing because…") | an ADR |
| A requirement, rule or threshold ("an order over €500 needs approval") | the SPEC, then tests |
| A general programming term (timeout, retry, cache, DTO, idempotency) | nowhere |
| A code-shape word (module, interface, seam, port, adapter) | `codebase-design` vocabulary |

Test before adding: is this concept unique to this project's domain? Only then.

### Bloated entry, trimmed

Before:
```md
**Refund**:
A refund is created when the customer cancels within 14 days. It is stored in the `refunds` table with status PENDING → APPROVED → PAID, and the Stripe API is called via RefundService. Refunds over €500 need manager approval.
```
After:
```md
**Refund**:
Money returned to a **Customer** for all or part of a paid **Order**.
_Avoid_: Chargeback, reversal
```
The 14 days and €500 rules go to the SPEC; statuses, table and service are code.

## Multi-context repos

If `GLOSSARY-MAP.md` exists at the root, it lists the contexts and where each `GLOSSARY.md` lives. Read the ones relevant to the topic; write a term into the context it belongs to; if that is unclear, ask. Without a map, there is one root `GLOSSARY.md`; do not create a map or split the file.

## Brownfield: building a glossary on request

1. Collect candidates from naming boundaries in the code: module and package names, table names, status and type enums, event names, CLI commands, public API resources. Note where two names seem to mean one thing, or one name two things.
2. Show a batch of about 5–10, most central first, each as a proposed entry:
   ```
   **Shipment** — the goods of one **Order** sent together in one parcel. _Avoid_: Delivery (used in src/fulfil/), Consignment. ➡️ keep as is
   ```
3. Write only what the owner confirms or corrects. Rejected candidates are not asked again in the same run.
4. Stop when the owner says so or the central concepts are covered; the rest arrive through ordinary work.
