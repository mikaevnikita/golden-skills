# /explain

> Package: `golden-learn`  ·  Invocation: owner command

Explains how one mechanism of the system works, traced through the real code as it is now, not from what such code usually does. It is narrow and deep: one flow, one feature, one piece of code. It is read-only and sits outside the paths: use it whenever you need to understand one part of the system.

## When to use

- "How does X work?" for a specific flow, feature or piece of code.
- Before changing an unfamiliar module, to see the real path first.
- To check an assumption about ordering, defaults or config that changes behaviour.
- During /tour, for a one-off question outside the tour's mission (the tour offers /explain for it).

**Not for:** a map of the whole project or a structured onboarding (/tour); finding or fixing a bug (/diagnose); an answer that did not land (/wait-what).

## How it works

1. **Take the question** (the argument hint asks "What mechanism should I explain?").
2. **Read the code in this session.** Every step of the path cites a `file:line` opened in this session. A step not opened is written as `not checked: <what>`, never as a confident step. Files read earlier, before a change, are read again. Terms come from `GLOSSARY.md`; a concept without a glossary term is described in plain words, not given a new name.
3. **Change nothing.** Only side-effect-free commands: reading files and configs, searching, running existing tests. No edits, installs, migrations, writing network calls or git commands that move state.
4. **Answer in chat**, short:
   - **Gist**: one or two sentences.
   - **Path**: numbered steps, each a `file:line` and what happens there.
   - **Non-obvious, and where it can break**: hidden coupling, ordering, defaults, config.
   - **Deeper into which step?** It ends with this question and stops.
5. **Boundaries.** Something that looks like a bug is named under "Non-obvious" with its `file:line` and a suggestion to run /diagnose; it is not investigated. A question spanning several mechanisms gets the one asked; the others are listed as candidates for the next /explain.

There is no interview about the owner's level: the short answer plus a deeper step on request replaces it. A file is written only on request.

## Inputs and outputs

| Reads | Writes |
|---|---|
| The code, configs and tests of the mechanism; `GLOSSARY.md` | An answer in chat; on request only, `.scratch/explain/<slug>.md` (same content, a Mermaid diagram if asked; no HTML) |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `teach` | The rule "only cite what you opened this session" (URLs in `teach`), adapted to `file:line` for code |
| Addy Osmani | — | — |

**Changed or left out:**
- No HTML lessons or quizzes from `teach`: a one-off explanation does not need them; learning mode is /tour.
- The skill itself (one mechanism, read-only, the four-part answer) is our own design.
- Added rationalizations against guessing: "standard pattern", "the name says what it does", "I read it before the change".

## See also

- /tour — onboarding into the whole project.
- /wait-what — re-pitch an answer that did not land.
- /diagnose — investigate a suspected bug.
