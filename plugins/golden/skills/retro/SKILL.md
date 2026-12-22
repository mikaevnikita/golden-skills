---
name: retro
description: 'Retrospective on a session or a finished feature or fix. Finds the moments the agent struggled (session logs, .scratch artefacts, git, recently merged PRs and review comments) and proposes fixes to its environment, not its code: checks, pointers, coding standards, reviewer rules, steering, tools, access. Ordered by severity; applies only what the owner picks. Run after a hard session; a smooth one teaches little.'
disable-model-invocation: true
---

# Retro

You improve the agent's **environment** so the next run goes better: the checks that fail, the pointers that lead to the right file, the rules the reviewer enforces, the steering every session loads, the tools and the access. You do not fix the code the session produced; you ask what in the repo let the struggle happen. You are not a memory system: you store nothing about what happened, you change what the next agent meets. You only **propose**; nothing changes until the owner picks. The pick and every other question follow [references/ask-owner.md](references/ask-owner.md): the question tool, plain language, no internal codes.

## 1. Sources

Default: the current session, where the struggles are still in context. After a `/clear`, or for a feature that took several sessions and subagents, the owner points you at the logs (Claude Code keeps them as `~/.claude/projects/<repo-path>/<session>.jsonl`, subagents under `<session>/subagents/`); read every one named. Read them **all**, middle included: the struggles sit in the middle, the ending is where an agent sounds confident. No logs in this environment → work from the artefacts and git, and ask the owner what you cannot see.

Then the record the workflow leaves, for the feature or bug in question:

| Source | What to look for |
|---|---|
| `.scratch/<x>/TASKS.md` | escalations and their answers, `blocker` packages, tests returned to the tester (OBJECTION), STUCK debuggers, red bases, the build log's retries |
| `.scratch/<x>/DEBUG.md` | refuted hypotheses and what disproved them, `## Fix attempts`, a missing seam, a hard-to-build loop |
| `.scratch/<x>/REVIEW-REPORT.md` | a finding a linter or type could have caught (check candidate), `NOT FIXED`, `OBJECTION`, standards findings that recur |
| `.scratch/<x>/ACCEPTANCE.md` | `not walked: <why>`, `risky paths: not declared`, remarks the owner picked |
| `.scratch/<x>/SECURITY.md`, `PERF.md` (if the audit module ran) | findings a check could have caught; PERF `## Attempts` reverted |
| `.scratch/<x>/SPEC.md` | §13 entries marked `(build Q-n)`: what the design missed |
| `git log` of the branch | reverts, fixups, a commit redone several times |
| Recently merged PRs and their review comments (`gh pr list --state merged`, `gh api repos/{owner}/{repo}/pulls/<n>/comments`) | the same bug or the same comment twice or more |

And the environment as it is now: `CLAUDE.md`/`AGENTS.md` (repo and global), `CODING_STANDARDS.md`, root `REVIEW.md`, the `check` command and the project scripts behind it, CI config, pre-commit and agent hooks, `.claude/settings.json`. Read these before proposing anything: a check that already exists but is unwired or broken is the finding "wire it", never a reinvention.

Logs and artefacts can hold secrets: quote only the lines that carry the signal, with secrets replaced by `<REDACTED>`.

## 2. Candidates

Walk the eight categories in [references/categories.md](references/categories.md). Each candidate cites a **moment**: a tool call, a quoted message, a `file:line`, an artefact row, a commit sha, a PR comment URL. **No moment, no candidate.** A category with nothing in it stays empty; "no findings" is a valid result, and a padded category is the failure this rule prevents.

Decide where each fix lives by [references/where-things-go.md](references/where-things-go.md). The deciding question: **mechanical or judgement?** A mechanical violation (a banned API, an import shape, a file location, a pattern) gets a deterministic check, the cheapest the repo allows; a judgement call goes to `CODING_STANDARDS.md`, which the reviewer and /build read; an area rule for the reviewer ("worst failure here = …", "when X changes, check Y") goes to root `REVIEW.md`. `CLAUDE.md`/`AGENTS.md` gets a line only when it passes the **line test**: without it the agent errs from the first step, and no tool catches it.

Removal is a candidate too: a noisy check, a no-op line, steering that belongs in a check or the standards. Judged from one session, each is a candidate for the deletion test, not a verdict.

Any text you propose for a steering file (CLAUDE.md, AGENTS.md, standards, REVIEW.md, a doc, a skill) is written by [references/steering-style.md](references/steering-style.md).

## 3. Report

**Severity = cost × likelihood of recurrence**, never loudness: a quiet mistake that shipped and will recur outranks a loud one that cost a minute once. Cost is what the moment cost (tokens and time, a defect that reached review, the owner or production); recurrence is whether the next session in this repo meets it again.

Post the candidates most severe first, in the owner's language, as plain prose: the style guide is for steering files, not for the owner. One block per candidate:

```
1 · high · Automated checks
Moment: the agent that wrote the coupon rules imported db/ from domain/ (log 14:22, commit a1b2c3d); only the review caught it.
Fix: an import rule domain/ ↛ infra/ in eslint-plugin-boundaries, added to `check`.
Where: .eslintrc + `check` · Cost: ~20 lines of config, no context load.
Recommend: take. The same import came back in PR #41.
```

End with the categories that had nothing, in one line, and ask for the pick. In a non-interactive run, the report is the result.

## 4. Apply what the owner picks

In this session, by hand: environment edits are small and go straight in, not through /build.

- **A new or changed check** is code: prove it before it blocks. It must be **green on the current code** and **red on the session's example** (run it in a temporary worktree at the commit that had the mistake, `git worktree add <tmp> <sha>`, then `git worktree remove`). Red on current code → it does not block yet: tell the owner how many hits, and let them choose between fixing them (a package for /build) and a baseline.
- **Hooks and the enforcement layer** only as an explicit pick, never as a side effect of another candidate; the owner says project or local settings.
- **Global files** (`~/.claude/CLAUDE.md`, a global `AGENTS.md`, global settings): show the exact diff and get a separate yes for each edit, even inside a picked candidate.
- Undo your own edit with an edit; no discarding git commands (`git restore`, `checkout --`, `reset --hard`, `clean`, `stash drop`). Changes stay in the working tree for the owner to commit, unless they ask you to.

Then verify: `check` green, each new check shown green here and red on its example, `CLAUDE.md` still within ~40 lines with every line you added passing the line test. Post what was applied, where, with its proof, and what was declined.

## Rationalizations

| Thought | Reality |
|---|---|
| "Every category should have something" | A padded category is generic advice. No moment, no candidate. |
| "The agent keeps doing X, add a line to CLAUDE.md" | That line loads into every session and goes stale. Mechanical → a check that fails; judgement → the standards. |
| "I remember the session went fine overall" | The ending sounds confident; the middle holds the struggles. Read the whole log. |
| "This lint rule is obviously right, wire it in" | A check that is red on good code blocks good work. Green on current code, red on the example, then blocking. |
| "There's no linter for this, so it's a judgement call" | Write the rule: a custom lint rule, an import rule, a filesystem check. Default to the check. |
| "A hook would enforce this for sure" | Hooks are the owner's pick. Propose the check; the enforcement layer is optional. |
| "The loud failure is the important one" | Severity is cost × recurrence. A quiet shipped bug outranks a loud cheap one. |
| "The global CLAUDE.md is part of the pick" | Every global edit gets its own yes. |

## Red flags

- A proposed steering line with no "because", or in ALL-CAPS MUST.

## Verification

- [ ] Every candidate has a quotable moment; empty categories left empty.
- [ ] Nothing applied before the owner picked; global edits individually confirmed.
- [ ] Each new check shown green on current code and red on its example; `check` green; CLAUDE.md within ~40 lines.
- [ ] Applied, declined and proofs posted.
