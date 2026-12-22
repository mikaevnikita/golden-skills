# Raw idea branch: diverge, then converge

Use this branch when the problem is known but no solution has been chosen yet, and the owner has agreed to it. It widens the options before the rounds narrow them. Be a sharp thinking partner, not a yes-machine: when a direction is weak, say so, specifically and kindly. If you are inside a codebase, ground the variations in what already exists (the architecture, prior art, constraints) and name it.

## 1. Diverge

1. **Restate as How Might We.** Write one line: "How might we <outcome> for <specific user> without <key constraint>?" Pitch it narrow enough to act on and broad enough to leave room for different solutions, with no solution embedded in it ("…build a chatbot" is a solution, not a problem).
2. **Ask 2–3 clarifying questions** as a normal round (each with a recommendation and a reason): who it is for specifically, what success looks like, and the real constraint. Add what has been tried and why now only if they are still unknown. Generate variations only once you know who it is for and what success means.
3. **Generate 5–8 variations** using the lenses that fit. Each variation gets a name, one or two sentences, and its core bet (what has to be true for it to work):
   - **Inversion**: do the opposite.
   - **Constraint removal**: what if budget, time or technology were no object?
   - **Audience shift**: the same thing for a different user.
   - **Combination**: merge it with an adjacent idea.
   - **10× simpler**: the version with half the steps and zero configuration.
   - **10× scale**: what it looks like at massive scale.
   - **Expert lens**: what someone in the domain would find obvious and an outsider would miss.

   Close with your honest read: which two or three look strongest and why. Ask which ones resonate, and wait for the owner.

## 2. Converge

1. **Cluster** the variations that resonated into **2–3 directions** that differ in substance, not just in wording.
2. **Score each direction** on the rubric:
   - **Value: painkiller or vitamin?** A painkiller solves an acute, frequent problem: people have workarounds and would switch. A vitamin is nice to have: people nod and don't change. Ask what they do today instead; the current workaround is the real competitor.
   - **Feasibility.** The hardest part, dependencies outside our control, how soon something can reach users. If the MVP still takes months, it is not minimal.
   - **Differentiation.** The one thing this does that the alternatives don't, and whether users care about it, not just the builders. From strongest to weakest: new capability, 10× better, new audience, new context, better UX, cheaper.

   Rank them high/low value against high/low feasibility, and use differentiation as the tiebreaker.
3. **Audit the assumptions** of each direction:
   - **Must be true**: if wrong, the direction dies. These get validated first.
   - **Should be true**: if wrong, the approach changes.
   - **Might be true**: secondary; leave them until the core holds.

   Also name what could kill each direction.
4. **Not Doing.** For the leading direction, list what it deliberately leaves out and why. Focus means saying no to good ideas.
5. Present the directions in chat, then ask through the question tool, your recommendation first with its reason. **The owner chooses.**

Format for each direction:
```
**Direction A: <name>**: <one line>
Core bet: … · Value: painkiller|vitamin, because … · Feasibility: … (hardest part: …) · Differentiation: …
Assumptions: must … / should … / might … · Could kill it: …
```

## 3. Hand back to the rounds

Once the owner has chosen, return to the ordinary rounds in SKILL.md, starting from the chosen direction.
- **Full mode**: §2 gets the HMW line; §4 the chosen direction with its reason, then each rejected direction with one line on why; §7 Not Doing; §9 the assumptions (must/should/might) and the kill risks; §13 the choice.
- **Short mode**: carry the chosen direction into the mini-spec's key decisions, and Not Doing into Out of scope.

## Frameworks: use when a lens is not enough

Pick the one that fits the idea. Running every framework mechanically is not the point.

- **SCAMPER** (reworking an existing feature): Substitute, Combine, Adapt (borrow from another domain), Modify (magnify or minimise), Put to other uses, Eliminate, Reverse/rearrange.
- **Jobs to Be Done** (unsure the problem is the right one): the functional, emotional and social job. "When I <situation>, I want to <motivation>, so I can <outcome>." The competitor is whatever the user hires for the job today, which is often a different kind of product altogether.
- **First principles** (every idea feels incremental): what is actually true, what is merely assumed, which assumptions are habit rather than law, and what you would build from the truths alone.
- **Constraint-based** (the idea keeps growing): one day to build it, one feature only, the obvious technology banned, 10 users versus a billion.
- **Pre-mortem** (during convergence): it is a year later and it flopped. Why? Which of those failures can be prevented, which ones change the idea, and which ones you accept.
- **Analogies** (during divergence): who has already solved a structurally similar problem in another domain? Look for structural similarity ("a two-sided marketplace with a trust problem"), not surface similarity ("Uber for X").
