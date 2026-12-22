# Models, reasoning and window

One choice per piece of work, made at the first command and reused by the later ones.

## Standard settings

Roles name a **tier**, not a model. Which model fills a tier depends on the harness and on what the owner has access to.

| Role | Who runs as it | Tier | Reasoning |
|---|---|---|---|
| Interview, design | /shape, /wayfinder, /blueprint, /diagnose; research subagents | strong | high |
| Coders | coder, fixer, interface materializer, merger, debugger; /fix, a small-feature /build | everyday | medium |
| Testers | tester | everyday | medium |
| Performance | /perf auditor, the performance lens | everyday | medium |
| Reviewers | design reviewer, review lenses, repeat reviewer, refuter | strong | high |
| Security | /secure auditor, the security lens | strong | high |
| Acceptance | /prove checker and walker | everyday | high |
| PR | /pr | everyday | low |

Context window: 200k where the harness can set it (Claude Code), otherwise its default.

## Find what is available

Before asking, never after:
1. **Harness**: recognise it and get its model list by [harness-models.md](harness-models.md).
2. **Fill the tiers from that list only.** Never offer a model from memory: the owner may not have it, and newer ones exist.
   - **strong**: the most capable model for hard reasoning and code. **everyday**: the balanced coding model, cheaper or faster than strong.
   - Judge by the harness's own descriptions and order, then by the vendor's naming (within one family, the newer generation and the larger size). Skip models marked preview, deprecated or free, unless there is nothing else.
   - Stay with the provider this session runs on. Another connected provider means the code goes to another company and maybe another bill: take it only if the owner picks it.
   - Cannot tell which is stronger → the session's current model is strong, and you say you are not sure.
   - One usable model → it fills both tiers, and only the reasoning differs.
3. **No list to be had** → do not guess names. Offer the current model for everything, or let the owner type the names.
4. A reasoning level the model does not have → the nearest one it has. `max` means the highest it has.

## Choose once

1. `.scratch/<x>/MODELS.md` exists, names this harness, and its models are still available → use it, say so in one line, ask nothing. Another harness (no `Harness:` line means Claude Code) or a model that is gone → choose again for this harness, with the owner's earlier choice of tiers and reasoning as the recommended option.
2. Otherwise ask before the work starts, by [ask-owner.md](ask-owner.md): "Which models should do this work?" First show in chat the table with the real model names in place of the tiers, and one line on the harness and where the list came from. Options: **Standard settings (Recommended)**, naming both models; **Everything on the current model**; **Choose my own**. Say in the first option what else it does: critical pieces go to the strong model on high or max; in Claude Code, the 200k window is set for this project; where the harness needs agent files, they are created.
   "Choose my own" → four questions: interview and design · coding, tests and performance · review and security · acceptance and PR. Options are models from the list, the standard setting first in each; a finer change or another window is a free answer.
   The harness cannot give subagents their own model → say so, and offer only what works: the current model, or switching the session between commands.
3. Save the answer as `.scratch/<x>/MODELS.md`: `Harness:`, `Strong:` and `Everyday:` with exact model IDs, the table with the chosen values, the window, the date. If the folder has no name yet, save it when the folder is created. The owner changes it any time by saying so or editing the file.

No live owner: use the standard settings for subagents where they can be set without creating files, save nothing, and say so in the report.

## Critical pieces

Some work is too costly to get wrong on the everyday model. Such a piece goes to a stronger one, whatever its role in the table.

**Critical**: a mistake would lose money or data, open access to the wrong person, could not be undone, or would go unnoticed; or the logic is hard in itself (concurrency, a consistency rule across systems, a non-obvious algorithm). Long or boring work is not critical. Usually it is none or one or two pieces; if most are marked, the marking is wrong.

**Level**: the strong model, `high`. `max` when a mistake cannot be undone or would go unnoticed, or when `high` has already failed on it. `max` is slower and uses much more of the owner's limits, so say why.

**Mark it early.** Whoever writes the package adds `Model: strong high | strong max — <why>` to it; the tier, not a name, so the queue works in any harness (`opus` in an older file means strong). A piece that turns out critical later is treated the same from that moment. So is one that failed once on the everyday model: the next attempt goes to the stronger one.

**Run it:**
- **Subagents do the work**: start the piece's tester and coder on the marked level yourself, and tell the owner in one line: `Coupon payment goes to <model name>, highest reasoning: a mistake here charges customers twice.` If the owner chose "everything on the current model" or their own settings, ask first.
- **This session does the work** (/fix, a small-feature /build) on a weaker setting: stop before the piece and ask, by [ask-owner.md](ask-owner.md). Say which piece it is and what a mistake would mean. Options:
  - **A separate agent on the strong model (Recommended)**: only this piece costs more, nothing to switch. It gets pointers to the spec or DEBUG.md, the package, the files it may touch and the command's rules for tests and commits; you check its diff and run the tests yourself, as for your own work.
  - **Switch this session**: give the harness's commands for the strong model and the reasoning level, end the turn and wait for "go on". After the piece, give the commands to switch back.
  - **Leave it as it is**: cheaper, with the risk named.
  Name the real model in the options. No subagents, or they cannot get their own model → only the last two. Already on that level or higher → do not ask.

One answer covers the piece, not the rest of the work. Write what it ran on into the build log or the report.

## Apply

How each harness does it is in [harness-models.md](harness-models.md).

- **Subagents**: start each one with its role's model and reasoning. This file is the explicit request for them. One subagent with several roles takes the strongest of them. "Everything on the current model" → set neither.
- **This session**: you cannot switch your own model. When the command itself is a role in the table and the session is not known to match, give the owner the switch commands once, before the work (a critical piece is the exception, see above). Then carry on; do not wait or repeat it.
- What the harness cannot set, or refuses, name in one line and run on the session's settings. Never report a model you did not see applied.
