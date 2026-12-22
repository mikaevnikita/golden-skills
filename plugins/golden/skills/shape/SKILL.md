---
name: shape
description: Interview the owner about a feature or idea until you share one understanding, then capture it as a mini-spec approved in chat and saved to .scratch/<feature>/SPEC.md (short mode) or as the business part of .scratch/<feature>/SPEC.md, written as you go (full mode). Run it before /build or /blueprint.
disable-model-invocation: true
---

# Interview

Interview the owner until you can predict their answers, and write down what they decide. The owner makes the **decisions**. Finding **facts** is your job: read the code, docs, `GLOSSARY.md` and ADRs yourself, and ask the owner only what the environment cannot tell you.

This needs a live owner. In a non-interactive run (CI, scheduled job, autonomous loop), report the underspecified ask as a blocker and stop.

Every question, gate and summary goes to the owner by [references/ask-owner.md](references/ask-owner.md): through the question tool, in plain language, without internal codes.

## Start

1. Read `GLOSSARY.md` at the repo root, the ADRs (`docs/adr/` or the repo's own location), `AGENTS.md`/`CLAUDE.md`, and the code in the area. If `.scratch/<feature>/SPEC.md` already exists, resume from it: §13 holds what is decided and §12 what is open. If the owner brings back answers from an addressee, log each answer in §13 marked "from <addressee>", remove the §12 items it closes, and leave "don't know" answers in §12.
2. Open with your read of the ask, in one sentence, and an honest confidence:
   ```
   HYPOTHESIS: <what you think they want>
   CONFIDENCE: ~NN% — missing: <what is unresolved>   (the reason is required below ~70%)
   ```
3. Propose a **mode** and say why. The owner confirms it.
   - **Short**: fits one session; 3–10 questions; the output is a mini-spec approved in chat, then saved to `.scratch/<feature>/SPEC.md`.
   - **Full**: spans several sessions and goes on to /blueprint; the output is `.scratch/<feature>/SPEC.md`, written during the interview.
   - If the work is several features at once, propose splitting it first and interview one piece at a time.
   - If it needs more than one session with the route still unclear, or bundles several independently testable capabilities, propose /wayfinder instead.
   - If short mode passes ~10 questions, propose switching to full.
4. **Models.** In the same call as the mode, ask which models do the work ([references/models.md](references/models.md)), unless `.scratch/<feature>/MODELS.md` exists. This command is the role "Interview, design".
5. **Raw idea branch.** If there is a problem but no chosen solution, propose the idea-refine branch. Once the owner agrees, read [references/idea-refine.md](references/idea-refine.md) and follow it. After the owner picks a direction, return here to ordinary rounds.

## Rounds

Map the work as a **design tree**: each decision branches into the decisions that hang off it. The **frontier** is every decision whose prerequisites are settled. Ask it in **rounds** of at most 4 questions, one call of the question tool each. If one question depends on another that is still open in the same round, it goes in a later round.

Before each round, one line in chat: `Confidence: ~NN% — missing: <…>`. Each question says what will happen for the user, gives 2–4 options with what each costs, and puts the recommended one first with the reason: the evidence or reasoning behind it.

- The recommendation is a guess you can be visibly wrong about. Sometimes guess in a direction you expect the owner to push back on.
- After each round, recompute the frontier: answers unblock new branches. If an answer changes an earlier decision, reopen that branch.
- **Want vs should-want.** When an answer sounds like best practice rather than a want ("scalable", "clean", "the standard way", "I should probably…"), ask: *"If you didn't have to justify this to anyone, what would you actually want?"*
- **Passive owner.** After a run of bare "yes" answers, name it and ask which recommendation they would push back on. An interview where they never disagree has given you your own opinion back.
- **Ungrillable.** Some questions are settled only by something to look at, measure or try (how a flow feels, whether a library holds up). Stop rephrasing them and record each one as a **spike** for /blueprint.
- **Not the owner's call.** When only someone else can answer a question, record it as an open question with its addressee; the owner takes it to them.

## Language

- Check every domain term against `GLOSSARY.md`. When the owner's use conflicts with it, say so right away. Look at `_Avoid_` and the ADRs first, and do not reopen a question they already settle.
- **Fuzzy words** ("fast", "simple", "many", "secure", an overloaded noun) become a number, an observable condition or a canonical term, and the owner confirms it. In full mode the detailed rule is in the SPEC template.
- Test the boundaries between concepts with concrete scenarios you invent ("an order is half shipped and the customer cancels: what happens?").
- When the owner states how something works, check whether the code agrees, and point out any contradiction.
- **Write a term to `GLOSSARY.md` as soon as the owner confirms it**, in both modes (create the file if missing): `**Term**:` one or two sentences on what it *is*, then `_Avoid_: synonyms`. Only project terms: no implementation details, decisions (ADRs), requirements (the SPEC) or general programming terms; delete one that has fallen out of use.

## Capture (full mode)

- Once the mode is confirmed, create `.scratch/<feature>/SPEC.md` from [references/spec-template.md](references/spec-template.md) with `Status: draft`. Make sure `.gitignore` contains `.scratch/`; add it if missing.
- **After every round, before you ask the next one,** write the answers into their sections and append them to §13, the decision log, staying close to the owner's words. §13 is append-only: a changed decision is a new entry that names the one it replaces.
- **Record; do not decide.** The SPEC holds only what the owner said or confirmed. A guess of yours that is still unconfirmed goes in §9 as an assumption or in §12 as an open question. Content you invented is a defect.
- Technical decisions the owner makes go in §11, tech notes, marked as ADR candidates. /blueprint applies the ADR threshold and writes the ADRs.
- When the session runs long (many rounds, heavy context, questions getting worse), propose continuing in a fresh session from SPEC.md.

## Stop

Stop asking when any of these holds:
- the frontier is empty **and** you can predict the owner's reaction to your next three questions;
- the owner says stop. You still give the restate, and anything unresolved goes to open questions as it stands, without filling it in yourself;
- confidence has not risen for about three rounds in a row. Step back and say so: "N questions in, I still can't predict your answers; something foundational is missing." Then offer to reframe or cut the scope.

## Finish: short mode

Post the mini-spec in chat:

```
**<feature>**: mini-spec
Outcome · User · Why now · Success · Constraint · Out of scope   (one line each; Out of scope is mandatory)
User stories
- As <actor>, I want <…>, so that <…>. Accept: <one observable line>
Key decisions: <decision, close to the owner's words>
Test seams: <seam> — catches <…> / doesn't catch <…>   (the highest seam that tests the behaviour, existing ones first, as few as possible)
Tech notes & spikes: <…>
Open questions: <question> → <who answers>
Risks: <what can go wrong> → <what it means>   (from the fresh design review; open ones, then those already fixed)
```

**Before you post it**, write it to `.scratch/<feature>/SPEC.md` with `Status: draft` (`.scratch/` gitignored) and have a fresh agent review it, by [references/design-review.md](references/design-review.md). Fix what is yours, ask what is the owner's, and put every risk that held on the page. The file numbers the stories (`US-1`, …) for later agents; the chat does not. Then ask for approval through the question tool.

On an explicit "ок" (see below), this is the light Gate 1. Then:
1. Save the mini-spec exactly as approved to `.scratch/<feature>/SPEC.md`, headed `Status: approved <date>`. Then create `.scratch/<feature>/TASKS.md` as [references/tasks-queue.md](references/tasks-queue.md) says (`Base:` is the branch checked out now) with one package P1: `Source: shape`, `Approved: mini-spec ок <date>`, `Run by: /build`, the user stories as its tasks, `Tests:` from `Test seams:`, and a `Model:` line if a part of it is critical ([references/models.md](references/models.md)), naming that part. Fresh agents (the reviewer, a later session) cannot see this chat; the file is the only copy they get.
2. For each technical decision that is hard to reverse, surprising without context **and** a real choice between alternatives, write a short ADR yourself in the repo's ADR location (default `docs/adr/NNNN-slug.md`); one that contradicts an existing ADR says "Contradicts ADR-N, because…" and replaces it. Post one line per ADR: `Decision recorded: <decision>, because <why>; instead of <alternative> (<file path>)`.
3. End your turn and name the next step, normally /build in this session, unless the owner's "ок" already said what to do next.

## Finish: full mode

By now the SPEC already holds every decision. Restate in chat: the six §1 lines; the user stories, one line each; Not Doing; open questions with their addressees; spikes. Ask for approval through the question tool. On an explicit "ок", set `Status: interviewed <date>` and tell the owner that the next step is /blueprint, which they start. **Terminal turn**: stop there. Do not start /blueprint, write ADRs or plan tasks.

## What counts as "ок"

Only an explicit approval in answer to the restate: the approve option, or "ок", "yes", "да". These are not consent:
- "whatever you think" means they are delegating. Ask again, with two concrete options to choose between.
- "sounds good" or "sure, let's go" may be a polite exit. Ask: "Anything you'd change?"
- Silence, or moving on to something else, is not consent. Ask whether you missed something.
A correction is folded in, and you restate again.

## Rationalizations

| Thought | Reality |
|---|---|
| "The ask is clear enough" | Then the one-sentence hypothesis is easy to write and confidence starts high. Write it down and check. |
| "I'll write the spec up at the end" | Decisions soften when retold. Write them after each round. |
| "I can fill this gap sensibly" | A filled gap is an invented requirement. It goes to §9 or §12, marked as such. |
| "They said yes to everything, so we're aligned" | A run of yeses is passivity. Ask for the one they would push back on. |
| "One more rephrasing will settle it" | It is ungrillable. Record a spike. |
| "Out of scope is obvious" | Half of all misalignment is silent disagreement about non-goals. |

## Verification

- [ ] Restate given with all six lines; explicit "ок" received.
- [ ] Every confirmed term is in `GLOSSARY.md`.
- [ ] Full mode: every SPEC claim traces to §13; `.scratch/` is gitignored; `Status: interviewed`; turn ended.
- [ ] Short mode: a fresh agent reviewed the mini-spec; every risk that held was shown with its consequence.
- [ ] Short mode: the approved mini-spec is saved to `.scratch/<feature>/SPEC.md` and TASKS.md holds it as P1; an ADR was written for each decision meeting all three conditions, or none qualified.
