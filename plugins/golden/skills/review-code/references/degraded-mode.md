# No subagents

For an environment that cannot start fresh subagents. The entry gate, the lens checklists, the citation check, the fix rules and REVIEW-REPORT.md stay exactly as in SKILL.md; what changes is who reads the diff.

## A clean session first

A review in the session that wrote the code is confirmation bias. If this session built, fixed or discussed the code under review, end the turn: ask the owner to run `/clear` and then `/review-code`. Do nothing else first; only the owner can clear your context. A session that started with `/review-code` is clean.

## Lenses, one at a time

Run the entry gate and choose the lenses as usual. Then, for each lens in order (Spec, Standards, Correctness, Tests, then the triggered ones):
1. Start from only the diff, the spec and the check outputs, as the lens brief lists them. Do not reread or lean on what an earlier lens concluded.
2. Apply that lens's checklist and the brief's rules: citations, self-check against callers, guards and tests, pre-existing separated, judgement calls marked, no word limit, zero findings valid.
3. Write the lens block into `.scratch/<feature>/REVIEW-REPORT.md` with `Status: draft` before starting the next lens. The draft holds the conclusions so your working memory does not have to.

Mutation probes run in a temporary worktree or a temporary copy of the repo, never in the checkout under review.

## Verify, then fix

Check every citation as usual. For the fix round you play the roles in order, each by its brief in [fix-briefs.md](fix-briefs.md): tester (commit the tests before any production change), fixer (never touching the tester's files or §17 interfaces; your own mechanical diff check still applies), then the repeat reviewer on the fixes. You wrote those fixes, so save the draft and ask the owner to run `/clear` and `/review-code` again; the clean session starts with the repeat review. At most three rounds.

## Restartable

If the session runs long, the draft REVIEW-REPORT.md is the restart point: it records the tip, the lenses done and their blocks. A fresh `/review-code` that finds a draft for the same tip continues with the next lens, or with the repeat review if fixes are recorded, instead of starting over. The draft's "Fixes" table says which round is next.
