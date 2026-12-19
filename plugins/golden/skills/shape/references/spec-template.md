# SPEC.md: business part (§0–13)

Create `.scratch/<feature>/SPEC.md` from the skeleton below. Fill it **during** the interview: after every round, update the sections the answers touch and append to §13. Write the content in the owner's language, and keep the section numbers and headings as they are: /blueprint appends the technical part (§14–27) to the same file and refers to sections by number. Leave a section empty with `—` until there is something confirmed to put there. Do not fill it with guesses.

```markdown
# SPEC: <feature>

Feature: <feature> · Mode: full · Status: draft · Date: <YYYY-MM-DD>

## 1. Intent
- Outcome:
- User:
- Why now:
- Success:
- Constraint:
- Out of scope:

## 2. Problem

## 3. Users and actors

## 4. Solution (user's view)

## 5. User stories

## 6. Success criteria and business metrics

## 7. Scope
- In:
- Out:
- Deferred (V2):
- Not Doing:

## 8. Business constraints

## 9. Assumptions and risks

## 10. Domain terms

## 11. Tech notes → ADR/ARCH

## 12. Open questions

## 13. Decision log
```

## Section guidance

**§0 Meta.** The single status line. `Status: draft` while interviewing. Set `Status: interviewed <date>` only after the owner's explicit "ок" on the final restate. Any other reply leaves it at draft.

**§1 Intent.** The six-line restate, one line each, in the owner's words where possible. This is the header of the spec, and the same six lines go into the final restate. Out of scope is never empty.

**§2 Problem.** The problem from the user's side, without any solution in it. Add a How Might We line when it sharpens the problem: "How might we <outcome> for <user> without <constraint>?"

**§3 Users and actors.** Who uses it, who is affected, and which external systems take part. Add a JTBD line when the motive is not obvious: "When I <situation>, I want to <motivation>, so I can <outcome>."

**§4 Solution (user's view).** What the user sees and can do, with no modules, schemas or APIs. After the raw idea branch: the chosen direction and why, then each rejected direction with one line on why it was rejected.

**§5 User stories.** A long numbered list that covers the whole feature, including error, empty and permission cases.
`US-n: As <actor>, I want <capability>, so that <benefit>. Accept: <one observable line>`
Keep IDs stable: never renumber, and mark a dropped story `(dropped, see D-n)`. Given/When/Then scenarios and the test plan belong to /blueprint.

**§6 Success criteria and business metrics.** Measurable and confirmed by the owner. Translate each vague goal into a target and ask:
```
"Faster checkout" →
- Checkout completes in ≤ 3 steps
- p95 time from cart to confirmation < 60 s
→ Are these the right targets?
```
Each line is a number, a threshold or an observable condition, with how it will be measured where that is known.

**§7 Scope.** In: what this feature delivers. Out: what does not belong to it. Deferred (V2): good ideas postponed, one line each with the reason (this is the whole versioning mechanism; there is no delta-spec). Not Doing: deliberate refusals with reasons, which is where the trade-offs become explicit.

**§8 Business constraints.** Deadlines, compliance and legal, budget, compatibility with existing clients or contracts, and organisational limits. Technical choices go in §11, not here.

**§9 Assumptions and risks.** Grouped by weight, each with how it could be checked:
- **Must be true**: if it is wrong, the feature is pointless.
- **Should be true**: if it is wrong, the approach changes.
- **Might be true**: secondary.
Any guess of yours the owner has not confirmed goes here, prefixed `(agent's assumption)`. Add risks with their trigger.

**§10 Domain terms.** Only a list of the terms added or changed in `GLOSSARY.md` during this interview: `**Term**: new | changed`, with a link to `GLOSSARY.md`. The definitions live in the glossary, which is written as each term is confirmed, never here.

**§11 Tech notes → ADR/ARCH.** Technical decisions and constraints the owner stated (a stack they insisted on, an integration that is required, "no new services"). Mark each one `ADR?` when it looks hard to reverse, surprising without context, and a real choice; /blueprint decides and writes the ADRs. Also list **spikes** here: questions that talking cannot settle, each with what it must answer.

**§12 Open questions.** `- <question> → <addressee: owner | role/person> (<why it matters>)`. Questions for someone other than the owner are the owner's to take to that person. When a question gets an answer, delete it here and log the answer in §13.

**§13 Decision log.** Append-only, one entry per decision, close to the owner's words:
```
- D-7 (round 3) Q: Can a customer cancel a partly shipped order? → A: "Only the unshipped part, and refund it right away."
- D-12 (round 5, from <addressee>) … (supersedes D-7)
```
A changed decision is a new entry that names the one it replaces. Old entries are never edited. Every claim in §1–§11 traces back to an entry here.

## Fuzzy words: the rule

A fuzzy word stands for a decision nobody has made. Whenever one appears in an answer, or in your own draft text for §1, §4, §5, §6 or §7, resolve it before you write it down:

- **Quality words** ("fast", "scalable", "secure", "simple", "intuitive", "robust", "real-time", "reliable"): ask what number or observable condition would show it is met. Propose one with its reason, as a recommendation the owner can accept with "yes". "Fast" becomes "p95 < 300 ms on the list page"; "simple" becomes "done in ≤ 2 clicks with no settings".
- **Vague quantities and times** ("many users", "large files", "soon", "rarely", "real-time"): put a bound or an order of magnitude on them (`~10k users/day`, `files ≤ 50 MB`, `visible within 5 s`).
- **Open lists** ("etc.", "and so on", "all kinds of", "some cases"): enumerate them, or move the rest explicitly to Deferred or Not Doing.
- **Absolutes** ("always", "never", "every", "all"): probe them with one concrete counter-scenario, then write them as stated or narrow them.
- **Overloaded domain nouns** ("account", "user", "order", "cancel"): pin them to one canonical term, write it to `GLOSSARY.md` with `_Avoid_` listing the other words, and use only the canonical term in the SPEC.
- **Best-practice words standing in for a want** ("clean", "modern", "the standard way"): ask the want vs should-want question before writing anything.

If the owner cannot give a number, record your proposed value in §9 as `(agent's assumption)` and add the question to §12. Do not leave the fuzzy word in the text.
