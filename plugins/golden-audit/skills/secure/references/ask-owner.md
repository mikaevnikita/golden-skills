# Asking the owner

Read before the first question, gate or summary. It covers every question to the owner: interview rounds, gates, blockers, picks from a list.

## Use the question tool

- **`AskUserQuestion` available** (Claude Code; another harness may have its own question dialog): ask through it, not as text. Up to 4 questions a call, 2–4 options each, a header of at most 12 characters. The recommended option goes first, its label ends with "(Recommended)". "Other" is added for you; do not add it. `multiSelect: true` when several options can hold at once.
- **Not available or denied**: ask in text with the same content, options numbered, the recommended one first, so the owner can answer "1" or "yes". Then end the turn.
- **Only the main session asks.** A subagent has no dialog: it reports the question to you, and you ask.
- A question with no sensible options (a name, a free description) is asked in text.

## What every question holds

The owner may see only the dialog, without your earlier messages or the files. Each question stands alone:
1. **What happens**: what they or their users will see, or what is stuck, in one or two sentences.
2. **Options**: each one says what they get and what it costs or risks.
3. **Recommendation**: which one, and the reason, in that option's description.

## Plain language

- The owner's language. Short sentences. Words they would use to a colleague outside the project.
- **No internal codes**: no `D-11`, `P-6`, `Q-2`, `S-4`, `R-2`, `W1`, `§17`, "Gate 1", or finding IDs. Say what the thing is: "the coupon check at payment", not "S-4". Codes stay in the files; you match the answer back to its code yourself.
- **Pages the owner reads** (the approval page, DEBUG.md, ACCEPTANCE.md, SECURITY.md, PERF.md, the capability map): words first, the code only after them, in brackets or its own column, for the agents that read the file later. A line that is only a code (`R-1, R-3`, `blocked: Q-2`) is not allowed there. In chat the code is dropped.
- **Workflow jargon is a code too**: seam, wave, package, slice, tip, frontier, lens, blast radius, one-way door, escalation zone. Say "where the test sits", "part of the work", "cannot be undone", "who is affected".
- **Reread before you send**: would someone who has never opened these files understand every line? If not, rewrite it.
- A technical term only when the choice depends on it, explained in the same sentence.
- A risk is always a pair: what can go wrong → what it means for users, money, data or time.
- The same goes for everything else you post in chat: progress lines, summaries, gate pages. File paths, commands, branch names and shas are fine.

Bad: `Q2 — P3: §18 contract conflict with S-4. Keep D-11 or amend?`

Good:
> **Coupons** — A customer can now apply the same coupon twice if they click fast. How should the second click behave?
> - **Show "already applied" (Recommended)**: the order stays correct. One more message to translate.
> - **Ignore it silently**: nothing to translate, but the customer may think the button is broken.

## Gates and approvals

- Post the full page as text first, and say where the file is. Then ask in the dialog, with the two or three things that matter most repeated in the question (what gets built, what cannot be undone, the worst risk).
- Options: approve; change something; and, where it fits, stop or send back. Picking "approve" is an explicit "ок". Silence, "whatever you think" or "sounds good" is not.
- Recommend approval only if you would sign it yourself. Otherwise recommend the change.

## Picking from a list

Up to 16 items: `multiSelect`, at most 4 options a question, grouped by seriousness, each item named by what goes wrong. More than that, or a long tail of small ones: first ask "the serious ones (Recommended) / everything / let me choose / nothing", then the items only if they want to choose.

## When

- **A blocker is asked as soon as it is confirmed**, not at the end of a wave, a round or the command. Work that does not depend on it goes on.
- Questions that are ready together go in one call. A question that depends on an open answer waits for it.
- Do not ask what the code, the docs or an earlier answer already settles.
