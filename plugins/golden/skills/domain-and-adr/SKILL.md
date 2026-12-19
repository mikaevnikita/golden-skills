---
name: domain-and-adr
description: Domain language and decision records (GLOSSARY.md, ADRs). Use when a domain term is new, contested or means two things; when editing GLOSSARY.md or an ADR; when a hard-to-reverse decision is made; when a doc or ADR may have drifted from the code; or when asked to build a glossary for an existing repo. Just reading the glossary for vocabulary is not this skill.
---

# Domain and ADR

This is the *active* discipline: you are changing the domain model or the decision record, not just consuming it. Reading `GLOSSARY.md` and the ADRs before work is a habit every skill already has. /shape, /blueprint and /wayfinder carry their own copy of these rules; inside their run, their timing and file locations win.

Formats: [references/glossary-format.md](references/glossary-format.md) (entry format, stop-list, brownfield batches), [references/adr-format.md](references/adr-format.md) (repo convention, template, what qualifies, changed decisions), [references/drift-check.md](references/drift-check.md) (is a doc stale: read before calling any doc current or stale).

## Glossary

`GLOSSARY.md` at the repo root is **mandatory**: terms live there and nowhere else. A SPEC holds no definitions; its §10 only lists the terms added or changed, linked to `GLOSSARY.md`. The glossary diff is reviewed at Gate 2 (/prove) and in the PR.

- **Missing file**: create it the moment the first term is agreed, with the context heading and the terms of the current work only. Scanning the whole repo for terms happens only when the owner asks (below).
- **`GLOSSARY-MAP.md` present**: follow it; the term goes into the context glossary it points to; unclear which context → ask. Never create a map yourself.
- **Write on confirmation.** A term goes into the file the moment the owner confirms it, mid-conversation, one at a time. Only owner-confirmed terms are written: an agent-authored glossary nobody checked is worse than none, because later sessions treat it as true.
- **Settled is settled.** Before raising a term conflict, check the glossary's `_Avoid_` lines and the ADRs. If they already settle it, use the settled term and move on; do not ask again.
- **Challenge the language**, out loud, before changing code or the file:
  - the owner's use conflicts with the glossary → say so right away: "The glossary defines **Cancellation** as X, you seem to mean Y. Which?";
  - a vague or overloaded word ("account", "user", "process") → propose one canonical term;
  - a relationship between concepts → invent an edge scenario that forces the boundary ("an order is half shipped and the customer cancels: what happens?");
  - the owner says how something works → check the code; on a contradiction, quote the code back.
- **A glossary and nothing else.** An entry says what the thing *is*, in 1–2 sentences, with rejected words under `_Avoid_`. The stop-list (implementation details, decisions, requirements, general programming terms) is in the format reference. Code-shape words (module, interface, seam, port, adapter) belong to `codebase-design`, not the glossary.
- **Prune.** A term no longer used, or that has become generic, is deleted. The file shrinks as often as it grows.
- **Brownfield glossary, on request only**: collect candidate terms from the code (module names, tables, status enums, event names, CLI commands), show them to the owner in batches, write only what they confirm.

## ADRs

- **Threshold: all three.** Hard to reverse; surprising without context; the result of a real choice between alternatives. Miss one → no ADR. When declining one the owner expects, name the condition that failed. Choices below the bar stay in the SPEC or the commit message.
- **Write it yourself**, without offering or waiting for permission. Review happens at the gates. Write it once the decision is final:
  - /blueprint: draft in `.scratch/<feature>/adr/`, moved to `docs/adr/` after the Gate 1 "ок";
  - /wayfinder: draft in `.scratch/<effort>/adr/`, moved on the map gate;
  - short path (/shape short mode): right after the mini-spec "ок";
  - anywhere else (/build, /fix, a conversation): at the moment of the decision, on the current branch.
- **Post one line** per ADR written: `ADR-NNNN: <decision> — <why it clears the bar: hard to reverse / surprising / chose X over Y>`.
- **Repo convention first**: location, numbering, template, statuses. Default when none: `docs/adr/NNNN-slug.md`, a title and 1–3 sentences. When the repo's own evidence conflicts (two folders, two numbering schemes), show the owner; do not add a third.
- **Contradicting an ADR** is never silent. Say "Contradicts ADR-NNNN, because…", write a new ADR that lists the old approach under Considered Options, and delete the old one (git keeps it), unless the repo's convention keeps superseded ADRs.
- An existing ADR that fails the bar, or that the code has moved on from: point it out with evidence; delete or replace it on the owner's word.

## Drift and comments

- **Is a doc current?** Decide from git history, never from how confident the doc sounds. Use [references/drift-check.md](references/drift-check.md); an undetermined order is "can't tell", never "current".
- **Code comments say why, not what**: the constraint, the rejected alternative, the gotcha that bit, at the line where it bites, with a link to the ADR when there is one.
- Other docs have other owners: README and `AGENTS.md`/`CLAUDE.md` → /retro, CHANGELOG → /pr, OpenAPI/ER → /blueprint.

## Rationalizations

| Thought | Reality |
|---|---|
| "I'll collect the terms and write the glossary at the end" | Inline, on confirmation. A glossary written at the end summarizes a session; terms get lost with it. |
| "This detail is useful, I'll put it in the glossary" | Detail goes in code, ADRs or the SPEC. That habit is how a glossary turns into a 3,000-line spec. |
| "Let me ask which word they prefer" | Check `_Avoid_` and the ADRs first. Reopening a settled dispute costs the owner a round. |
| "I'll ask before writing the ADR" | The owner decided: you write; they review at the gate. |
| "Worth an ADR, just in case" | All three conditions or none. An ADR for every choice is a diary nobody reads. |
| "The new decision replaces the old ADR quietly" | Say "Contradicts ADR-NNNN, because…". A silent override reads as an accident. |
| "The doc looks up to date" | Ask git. Shallow history means "can't tell". |

## Red flags

- A term used in a SPEC, test name or ticket that is not in `GLOSSARY.md`, or a word listed under `_Avoid_`.
