# Degraded mode

For an environment without subagents or without git worktrees. The plan, the order, the checks and the escalation rules stay exactly as in SKILL.md; what changes is who does the work and where.

## Subagents but no worktrees

Run packages one at a time on `build/<feature>` itself, in TASKS order; parallel packages in one checkout would collide. Each package still gets a fresh tester and then a fresh coder, with the same briefs (worktree = the main checkout). There is no merger: each package lands where it is built, so run `check` and build after each package, and treat that as the end of its "wave". No fixture copying is needed.

## No subagents

You play every role yourself, one at a time, sequentially on `build/<feature>`:

1. Materialize the interfaces (the materializer brief, done by you), commit, compare with §17.
2. For each package in TASKS order: tester role, then coder role, each following its brief as if it were handed to you. Commit at the end of the tester role, before any production code. Your own mechanical checks still apply: the test files and interfaces must be unchanged since their shas, the files ⊆ the zone, the `Entry:` chain present.
3. After each package: `check` and build on the branch; red → debug by the debugger brief, at most 3 attempts per red group, then escalate.

**Restartable boundary.** At every role boundary (interfaces → tester → coder → next package), write a build log entry before going on, so a fresh session can resume from TASKS.md alone:
- the package status and the next step;
- the shas (interfaces, tester, last coder commit) and the working-tree state (clean, or what is uncommitted and why);
- the commands run and their outcomes;
- open questions, risks and approvals needed.

**Between packages**, end the turn and ask the owner to run `/clear` and then `/build`. A fresh context per package is what keeps the next tester from writing tests shaped by the last coder's code. You cannot clear your own context; only the owner can. Do not ask for it between roles inside a package.

## Escalation

Ask the owner as soon as the blocker is confirmed (SKILL.md, "Escalation"). An answer unblocks the package at once; without one it is skipped, with its question in TASKS. Continue with the next package that does not depend on it (by TASKS or by an overlapping file zone). End the turn, repeating the open questions, only when everything left is blocked or waiting. Without a fresh refuter, do the refuter pass yourself before asking: search the SPEC, ADRs, glossary and code for the answer, and write down where you looked.
