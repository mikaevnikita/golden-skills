# Ticket types

Every ticket asks a question whose answer is a product decision, a constraint, or a fact a decision waits on. A ticket that reads "build / set up / implement X" is mis-typed or belongs after the map.

Each type is **HITL** (resolved only in a live exchange with the owner, who speaks for themselves) or **AFK** (you or a subagent alone).

| Type | Mode | Use when | Resolved when |
|---|---|---|---|
| grilling | HITL | The default: talking it through settles it | The owner says "ок" to the restated decision |
| research | AFK | A fact outside this session's reach blocks a decision | `research/NN.md` is written |
| spike | HITL | Only something to try, measure or look at settles it | The owner picks an option |
| task | either | Nothing to decide, but manual work blocks a decision | The work is done and its facts recorded |

## Grilling

The shape round format, kept short:

```
❓ **Q1 — <title>**: <question in one or two lines; the options, if any>
➡️ <recommended answer> — <why, one line: the evidence or reasoning>
```

- At most 3–5 questions a round; a question that depends on another open one waits for the next round. Word each so "yes" accepts the recommendation.
- One ticket, one decision. When the talk drifts to another ticket's question, note it there and come back.
- Open by linking the research findings and resolved tickets this one rests on, one line each, so the owner sees why the question is asked.
- Facts are yours: read the code, the docs, the research. Ask the owner only what is theirs.
- Fuzzy words ("fast", "many", "secure") become a number or an observable condition the owner confirms. A constraint is written with its number.
- Close with the decision restated in one to three lines and "ок?". The owner's explicit "ок" resolves the ticket; their words go into `## Answer`.
- You never answer your own questions. A run of bare yeses: ask which recommendation they would push back on.

## Research

A fact lives outside the session: vendor docs, a third-party API, prices and limits, regulation, a large reading of this codebase ("what is already true here" in brownfield).

- Runs in a **fresh subagent**, started right after charting (or when the ticket appears), in parallel with other research. Brief it with pointers, not summaries:
  ```
  Research ticket .scratch/<effort>/issues/NN-<slug>.md.
  Answer its Question. Read the sources yourself; cite each claim (URL or file:line).
  Write .scratch/<effort>/research/NN.md: Question · Findings (cited) · Confidence and gaps ·
  Options this opens or closes for the decision (no recommendation as a decision).
  Write nothing else. Edit no code. Do not install anything.
  ```
- Check the citations that the decision will rest on before you resolve the ticket.
- A research ticket **always blocks the grilling ticket** where its findings are discussed. A finding is never recorded as a decision: the owner decides in that grilling.
- Feasibility result ("X is possible within the budget", "the API caps at 100 req/s") is written in the grilling's answer as a **constraint**, not as a chosen solution.

## Spike

Replaces a prototype. Use it when the question is "is X feasible and what does it cost" or "how should this look or behave" and talking cannot settle it.

- **Timebox** agreed with the owner before you start (default: this session). Out of time → report what you learned and stop.
- Code only in `.scratch/<effort>/spikes/NN-<slug>/`: throwaway, never imported, never copied into the product, never a foundation for the first epic.
- Build two or three variants when the question is a choice; one when it is "is it possible".
- Present what was tried, what was observed or measured, and the cost of each variant, with a ➡️ recommendation and its reason. **Only the owner picks.** The ticket stays `claimed` until they do.
- `## Answer`: the owner's pick in their words, the evidence, a link to the spike folder. The answer is a product decision or a constraint; the concrete technical solution stays for /blueprint.

## Task

Manual work that must happen before a decision can be made: sign up for a trial to judge a vendor's API, get access to a system, export a data sample into `.scratch/` to see its shape.

- You do it where you can (AFK); otherwise give the owner a precise checklist (HITL).
- `## Answer`: what was done and the facts later tickets need (where the credentials live, never their values; URLs; row counts).
- **Guard:** a task that leaves behind something the destination ships (product code, schema, CI, repo config, infrastructure meant to stay) is a piece of the build: the wrong type. Turn it into the question it hides, or move it past the map.

## Is it a ticket here at all?

| Answer would be | Where it goes |
|---|---|
| A product decision, scope, a requirement-level constraint, a module boundary or build order | A ticket |
| A stack, architecture, API, schema, threshold, or a concrete technical solution | `For /blueprint` on the map |
| Beyond the destination | Out of scope |
| Known to be coming, not sharp yet | Not yet specified |
| Only someone other than the owner can answer | A ticket with `Addressee:`; the owner takes it to them |
