# Design review

A fresh agent reads the design before any code exists and before the owner approves it. Mistakes are cheapest here. The author's session never does this review itself: it holds the assumptions that shaped the design.

## Brief

Role "Reviewers" in [models.md](models.md). Pointers only, no retelling.

```markdown
Review this design before anyone writes code. Find what will go wrong if it is built exactly as written.

- Design: <abs path>/.scratch/<feature>/<SPEC.md (whole) and TASKS.md | mini-spec file>
- Repo: <abs path> at <sha>; ADRs in <path>; `GLOSSARY.md`; `AGENTS.md`/`CLAUDE.md`
- Interface compile output: <abs path> | none

Look for:
- a wish of the owner (decision log, user stories) the design drops, bends or contradicts;
- cases it does not answer: errors, empty and repeated input, two users at once, partial failure, old data;
- claims about the existing code, a library or a service that are not true: open the code or the docs and check;
- steps that cannot be undone, or that break while old and new code run together;
- access, personal data, money, secrets: who can do what they should not;
- load: what grows without a limit;
- a rule or scenario no planned test would catch; work that no package covers;
- parts more complex than the need.

Per risk:
- What can go wrong, in plain words, no codes
- What it means for users, money, data or time
- How likely, and why
- Evidence: SPEC section or `file:line`
- Severity: Blocks (do not build this as is) | Serious | Minor
- What to change

No word limit. Zero risks is a valid answer; do not invent any. Read-only. Discipline skills may be loaded (tdd, codebase-design, domain-and-adr); no slash commands, no subagents.
```

## After it

1. **Check the evidence** of each risk yourself. One that does not hold is dropped, with the reason in the record.
2. **Fix what is yours**: a gap or mistake you can close without changing what the owner decided. What changes meaning, cost or reversibility is asked now, by [ask-owner.md](ask-owner.md), not saved for the approval.
3. **The design changed** → a fresh reviewer again, with the list of changes. At most three passes; what is still open goes to the owner.
4. **Tell the owner every risk that held**, in plain language with its consequence:
   ```
   Risks a fresh reviewer found
   Open:
   - <what can go wrong> → <what it means for you or your users>. <what I suggest>
   Already fixed in the design:
   - <what could have gone wrong> → <what it would have meant>. <what changed>
   ```
   No risks → say that a fresh agent looked and found none. A `Blocks` risk still open → do not recommend approval.
5. **Record** in `.scratch/<feature>/design/review.md`: each pass, its risks, evidence and what happened to each.

**No subagents**: save the design, ask the owner to run `/clear` and the same command again, and do the review first thing in the clean session by the same brief. If they decline, review it here and say on the approval page that the check was not independent.
