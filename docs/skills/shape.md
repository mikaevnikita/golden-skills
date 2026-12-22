# /shape

> Package: `golden`  ·  Invocation: owner command

/shape turns an ask into one shared understanding between the owner and the agent before any design or code. The agent interviews the owner, finds the facts itself, and writes down only what the owner decides. It is the first step of the small and medium paths. Short mode ends in a mini-spec approved in chat (the light Gate 1), followed by /build. Full mode ends in the business part of `SPEC.md`, followed by /blueprint.

## When to use

- A feature exists in the owner's head, but the requirements are not written down.
- The ask is underspecified: unclear who it is for, why now, or what counts as success.
- There is a problem but no chosen solution, and the options should be laid out first.
- Resuming an interview from `.scratch/<feature>/SPEC.md`, or bringing back answers from someone else.

**Not for:** a multi-session effort with an unclear route or several independently testable capabilities (/wayfinder); technical design and slicing (/blueprint); bugs (/diagnose); non-interactive runs, where the skill reports a blocker and stops.

## How it works

1. **Read first.** The agent reads `GLOSSARY.md`, the ADRs, `AGENTS.md`/`CLAUDE.md` and the code in the area. An existing `SPEC.md` is resumed from its decision log (§13) and open questions (§12).
2. **Hypothesis and mode.** It states its reading of the ask in one sentence with a confidence level, then proposes short mode (one session, 3–10 questions) or full mode (several sessions, goes on to /blueprint). The owner confirms. It may propose splitting the work, or /wayfinder instead. In the same call it asks which models should do the work: the standard settings, or the owner's own ([details](../install.md#models-reasoning-and-window)).
3. **Raw idea branch (optional).** With no chosen solution, it widens to 5–8 variations, narrows them to 2–3 scored directions, and the owner picks one.
4. **Rounds.** Questions come in rounds of at most 4, through the harness's question dialog (`AskUserQuestion` in Claude Code, `question` in OpenCode, `ask_user` in Gemini CLI, …) or as text where there is none. Each says what the user will see, gives options with their cost, and puts the recommended one first. Fuzzy words become numbers or observable conditions. Questions only something to try can settle become spikes for /blueprint; questions only someone else can answer become open questions with an addressee.
5. **Capture.** Confirmed terms go into `GLOSSARY.md` at once. In full mode `SPEC.md` is updated after every round. Anything the agent guessed goes into assumptions or open questions, never into the spec as fact.
6. **Stop.** The interview ends when the agent can predict the owner's next answers, when the owner says stop, or when confidence stops rising for about three rounds.
7. **Design check (short mode).** Before the owner sees the mini-spec, a fresh agent looks for what will go wrong if it is built as written. Every risk that holds is on the page in plain words with its consequence.
8. **Approval.** Only the approve option or an explicit "ок", "yes" or "да" counts; "whatever you think" and "sounds good" do not.
   - Short mode: the agent saves the mini-spec to `SPEC.md` (`Status: approved`), creates `TASKS.md` with the mini-spec as package P1, writes ADRs for decisions that meet the three-condition threshold, and names /build as the next step.
   - Full mode: it sets `Status: interviewed` and ends its turn. The owner starts /blueprint.

## Inputs and outputs

| Reads | Writes |
|---|---|
| `GLOSSARY.md`, ADRs, `AGENTS.md`/`CLAUDE.md`, code in the area | `.scratch/<feature>/SPEC.md` (mini-spec, or business part §0–13); in short mode also `TASKS.md` (P1) and `design/review.md` |
| Existing `.scratch/<feature>/SPEC.md` (to resume) | `GLOSSARY.md` (terms as the owner confirms them) |
| Answers the owner brings back from addressees | ADRs (short mode only, by threshold) |
| | `.scratch/<feature>/MODELS.md`; `.gitignore` entry for `.scratch/` |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `grilling` | Design tree, rounds by frontier, a recommended answer to each question, "facts are the agent's job, decisions are the owner's" |
| Matt Pocock | `domain-modeling` | Language discipline: fuzzy terms, scenario tests, checking against the code, the glossary format with `_Avoid_`, the three-condition ADR threshold |
| Matt Pocock | `to-spec` | "Record, don't decide"; a long numbered list of user stories |
| Addy Osmani | `interview-me` | Hypothesis plus confidence, want vs should-want, the Outcome/User/Why now/Success restate, strict rules for what counts as "ок", the terminal turn, no non-interactive runs |
| Addy Osmani | `idea-refine` | The raw idea branch: How Might We, variation lenses, painkiller/vitamin, the assumption audit, Not Doing |
| Addy Osmani | `spec-driven-development` | Measurable success criteria, explicit assumptions, Deferred (V2) in the spec |

**Changed or left out:**
- Rounds of up to 4 questions, not one at a time: fewer trips to the owner at the same depth.
- The spec is written during the interview, not at the end: decisions soften when retold.
- Two modes, so small features skip the full pipeline.
- No ADRs mid-interview; technical decisions are notes for /blueprint (short mode writes ADRs after "ок").
- No issue tracker or per-phase gates; not triggered by phrases like "grill me".

## See also

- /blueprint — technical design and Gate 1 after a full interview.
- /build — builds the feature after a short interview.
- /wayfinder — for efforts too large or foggy for one interview.
- `domain-and-adr` — the glossary and ADR rules this skill applies inline.
