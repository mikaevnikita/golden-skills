# Steering style

How to write the text of any file an agent consumes: `CLAUDE.md`/`AGENTS.md`, `CODING_STANDARDS.md`, `REVIEW.md`, a doc behind a pointer, a skill. The report to the owner is not steering: it is plain prose.

The aim is not the same output every run but the same **process** every run.

## Pointers

A **pointer** is a line in context that names material out of context and says when to reach it: a skill's description, a `CLAUDE.md` line naming a doc. Its wording, not its target, decides whether the agent reaches the material.
- Say what the material is and list the **branches** (distinct cases) that should trigger it. Put the leading word first.
- One trigger per branch; synonyms of one branch collapse into one.
- A must-have target behind a weak pointer: sharpen the wording first; inline the material only if that fails.

## Two loads

- **Context load**: always-loaded text (`CLAUDE.md`, descriptions) costs tokens and attention every turn, whether it fires or not.
- **Cognitive load**: the human must remember which files and commands exist. Spend it where human judgement matters.
Material behind a pointer pays only for the pointer's line.

## Hierarchy

Steps (ordered actions) and reference (rules, facts) sit on a ladder: in-file steps → in-file reference → reference in a separate file behind a pointer.
- Inline what every branch needs; push behind a pointer what only some branches reach. Reference buried among steps makes the steps a coin-flip.
- **Co-locate**: a concept's definition, rules and caveats under one heading.
- **Sprawl** (too long, even if every line is live) thins attention; cure it by disclosure and splitting by branch.

## Steps end on a completion criterion

Each step ends on a condition that tells done from not-done. Vague bounds ("understood") invite premature completion. Strong criteria are checkable and exhaustive ("every modified model accounted for"). Sharpen the bound before splitting a sequence.

## Leading words

A compact word the model already knows (_tight_ loop, _red_, _fog of war_) anchors a region of behaviour in one token. Repeat the word, not the explanation. Replace a triad or a sentence that gestures at one idea with that word. A coined word recruits no priors; reach for an existing one first.

## Positive, with a reason

- State the target behaviour ("write one-line comments"); a prohibition makes the forbidden thing more available. Keep a ban only as a hard guardrail you cannot phrase positively, and pair it with the positive target.
- Every rule carries "…because …". The reason lets the agent apply it to the case the rule did not foresee.
- No ALL-CAPS MUST, IMPORTANT, NEVER: emphasis by volume pushes the model to overapply the rule; the reason does the work.

## Pruning

- **Single source of truth**: each meaning in one place. Duplication costs tokens and inflates the meaning's weight.
- **The environment is a source of truth** (scripts, configs, the directory layout, `--help`). A line restating it is a cache that goes stale. Write only what the agent cannot find by looking: the unwritten convention, the reason behind a choice, the gotcha no config confesses.
- **Relevance**: a line that never bears on the work, or that the code has outgrown, is **sediment**. Remove it; adding feels safe, removing is the discipline.
- **No-ops**: a sentence the model already obeys by default says nothing at a cost. Test against the default behaviour, not your own reading; delete the whole sentence. A leading word too weak to beat the default (_thorough_) needs a stronger word (_relentless_), not more words.

## Skills

- **User-invoked** (`disable-model-invocation: true`): no context load; the description is a one-line summary for the human.
- **Model-invoked**: the description is an always-loaded pointer carrying the trigger branches. Choose it only when the agent, or another skill, must reach it on its own.
- Split a skill by sequence when later steps tempt the agent to rush the current one, or by invocation when a distinct trigger word should fire part of it alone.
- The body holds what differs from the model's default behaviour, plus the rationalizations and red flags; tutorial material goes to `references/` or away.
