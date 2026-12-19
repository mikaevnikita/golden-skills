# RESOURCES.md format

`.scratch/tour/RESOURCES.md` is the curated set of trusted sources for this project. Lessons draw knowledge from here, not from what the model expects such a project to contain.

## Structure

```md
# <project name> resources

## Knowledge

- `src/billing/invoice.ts:40@a1b2c3d` (createInvoice)
  Where an invoice is built and numbered. Use for: the billing flow, numbering rules.
- `docs/adr/0007-invoice-numbering.md`
  Why numbers are per tenant and gapless. Use for: any "why not a sequence?" question.
- `openapi.yaml` (paths `/invoices*`)
  The public contract of billing. Use for: request and response shapes.
- Commit `9f8e7d6` "split payments out of billing"
  The boundary between billing and payments, and its reason.
- https://www.postgresql.org/docs/16/sql-lock.html (opened 2026-12-19)
  Advisory locks used by the numbering. Use for: the locking exercise.

## Wisdom (people)

- billing: @alice (CODEOWNERS), Bob Smith (34 commits in 6 months)
  Ask about: numbering edge cases, what is safe to change.
- payments: @payments-team (CODEOWNERS)

## Gaps
- No ADR or doc for the retry policy in `src/jobs/`; only the code.
```

## Rules

- **From the repo first.** Code and tests, ADRs, `GLOSSARY.md`, README, `AGENTS.md`/`CLAUDE.md`, OpenAPI/ER, git history. An external URL enters only after you opened it this session; note the date.
- **Annotate every entry**: one line on what it covers and when to reach for it.
- **Code entries carry `file:line@sha`.** When the map is refreshed and a cited line moved, update the entry or drop it.
- **Wisdom is people of this team**: `CODEOWNERS`, then active authors by `git log --since=6.months --format='%an' -- <path> | sort | uniq -c | sort -rn`. Names only as the repo records them; no contact details beyond that.
- **Gaps are explicit.** A module the mission needs with no doc or ADR is listed under Gaps; it tells the owner whom to ask.
- **Prune.** A wrong, stale or off-mission source is removed, not buried.
