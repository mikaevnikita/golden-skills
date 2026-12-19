# `domain-and-adr`

> Package: `golden`  ·  Invocation: discipline (agent loads it)

The active discipline for the project's domain language and decision record: `GLOSSARY.md` and ADRs. Every skill reads them before work; this skill is for when they change. It fights context drift, a glossary that bloats into a spec, reopened disputes and unrecorded decisions. /shape, /blueprint and /wayfinder carry their own short copy of these rules; inside their runs their timing and file locations win.

## When to use

The agent loads it by its description when:

- a domain term is new, contested, or means two things;
- `GLOSSARY.md` or an ADR is being edited;
- a hard-to-reverse decision is made;
- a doc or ADR may have drifted from the code;
- the owner asks for a glossary of an existing repo.

**Not for:** just reading the glossary for vocabulary (every skill does that); code-shape words such as module, seam or port (`codebase-design`); README and `CLAUDE.md` (/retro), CHANGELOG (/pr), OpenAPI and ER diagrams (/blueprint).

## How it works

**Glossary**

1. `GLOSSARY.md` at the repo root is mandatory and the only home for terms; a SPEC's §10 only links to changed terms. It is created when the first term is agreed. An existing `GLOSSARY-MAP.md` is followed, never created.
2. Before raising a conflict, the agent checks `_Avoid_` lines and ADRs; if they settle it, it uses the settled term without asking.
3. It challenges the language out loud: glossary clashes, vague words, edge scenarios that force a boundary, claims the code contradicts.
4. A term is written the moment the owner confirms it. An entry says what the thing *is* in 1–2 sentences, with rejected words under `_Avoid_`; implementation details and general programming terms stay out, unused terms are deleted. A glossary for an existing repo is built only on request, in confirmed batches.

**ADRs**

5. Threshold: hard to reverse, surprising without context, a real choice. All three, or no ADR; a declined one names the failed condition.
6. The agent writes it itself once the decision is final: in /blueprint as a draft in `.scratch/<feature>/adr/`, moved to `docs/adr/` after Gate 1; in /wayfinder on the map gate; elsewhere at the moment of the decision. The owner reviews at the gates. One chat line per ADR says why it cleared the bar.
7. Repo convention first; default `docs/adr/NNNN-slug.md`, a title and 1–3 sentences.
8. Contradicting an ADR is never silent: "Contradicts ADR-NNNN, because…", then a new ADR that replaces it. An existing ADR that fails the bar or has drifted is reported with evidence and changed only on the owner's word.

**Drift and comments**

9. Whether a doc is current is decided from git history, never from its tone; an undetermined order is "can't tell". Code comments say why, not what, linking the ADR.

## Inputs and outputs

| Reads | Writes |
|---|---|
| `GLOSSARY.md` (or `GLOSSARY-MAP.md`), existing ADRs | `GLOSSARY.md` entries, confirmed by the owner |
| The repo's ADR convention | ADRs in `docs/adr/` (or drafts in `.scratch/<feature>/adr/`) |
| Git history of docs and code (drift check) | One chat line per ADR; drift reports with evidence |
| The code, to check the owner's claims | "Why" comments at the line where they matter |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `domain-modeling` | Active language discipline (call out conflicts, canonical terms, edge scenarios, check against code); update the glossary inline; glossary format (what it *is*, `_Avoid_`, project terms only) and "a glossary and nothing else"; the three-condition ADR threshold; short ADR format; replace and delete superseded ADRs |
| Matt Pocock | `setup-matt-pocock-skills` (`domain.md`) | "Contradicts ADR-NNNN, because…" |
| Addy Osmani | `documentation-and-adrs` | Repo ADR convention first, surface conflicts; git-based drift check with shallow-clone caveats; comment the why, not the what; rationalizations |

**Changed or left out:**
- The agent writes ADRs itself; Pocock only offers them. Review is at the gates.
- The glossary is the only home for terms (a SPEC holds no definitions), so terms do not vanish with a squashed SPEC.
- An existing ADR is changed only on the owner's word (Pocock's agent deletes it itself).
- Left out: Osmani's broad "when to write an ADR" list, README, CHANGELOG and API docs (owned elsewhere), creating a `GLOSSARY-MAP.md`.

## See also

- /shape, /blueprint, /wayfinder — carry their own copy of these rules and decide when ADRs are written.
- `codebase-design` — code-shape vocabulary, kept out of the glossary.
- /retro — owns README and `CLAUDE.md`.
