---
name: build
description: Execute an approved .scratch/<feature>/SPEC.md and TASKS.md after /blueprint Gate 1, wave by wave (per package, a fresh tester writes the tests red, then a fresh coder makes them green), or build a small feature in this session after a short /shape. Ends on a built branch; /review-code comes next.
disable-model-invocation: true
---

# Build

You are the **orchestrator**. You execute the plan signed at Gate 1; you do not re-slice it, redesign it or review it. Hands-on work (interfaces, tests, code, merges, debugging) goes to fresh subagents, briefed with **pointers** (absolute paths, SPEC section numbers, shas), never with retold context. You run the checks, and you alone write statuses and the build log in TASKS.md.

You are autonomous until the end of the build. The owner hears from you at each wave boundary (one line), the moment a blocker appears, and at the finish. Everything you tell or ask them follows [references/ask-owner.md](references/ask-owner.md): the question tool, plain language, no internal codes.

Each subagent starts with the model and reasoning of its role from `.scratch/<feature>/MODELS.md`; no file → ask once, before anything else ([references/models.md](references/models.md)). A package with a `Model:` line, or a piece that proves critical on the way, goes to the stronger model as "Critical pieces" there says.

## Pick the mode

- **Full**: TASKS.md has `design` packages; subagents and git worktrees are available. Everything below.
- **Degraded**: as Full, but subagents or worktrees are missing. Read [references/degraded-mode.md](references/degraded-mode.md); it changes how packages run, not what is checked.
- **Small feature**: TASKS.md has no `design` packages (P1 comes from /shape short mode, the rest are appended). Read [references/small-feature.md](references/small-feature.md) before starting.
- **Appended packages**: TASKS.md is a queue other commands append to (acceptance remarks, bugs, owner requests, blockers; [references/tasks-queue.md](references/tasks-queue.md)). Run a package only if it is yours (`Run by: /build`, or no such line) and approved by its `Approved:` line; `Run by: /fix` is not yours, skip it; `needs owner` waits like `blocked`.
- None of these: stop; the next step is /blueprint (or /shape).

## Start

1. **Approved plan.** Design packages: SPEC and TASKS both carry `Status: approved <date>`; `draft` means unsigned or hand-edited after signing: stop, next step /blueprint. Appended packages: their own `Approved:` line.
2. **Clean tree.** `git status --porcelain` shows nothing outside `.scratch/`. Otherwise stop and ask the owner to commit or stash; your commits must not absorb their work.
3. **Commands** come from SPEC §16: build, test (suite and one file), lint, typecheck, aggregate `check`, and the untracked fixtures list. A missing command is a design defect: escalate.
4. **`check` on the base commit.** Red, and W0 has a package that fixes `check`: expected, go on. Red otherwise: report what fails and stop. Someone else's red is the owner's call, never a silent fix.
5. **Continuation.** Any package past `todo` means this is a rerun of /build (there is no partial run): read the statuses and the build log, `git worktree list`, and confirm the logged shas exist. If the owner's message answers an open question, log the answer and unblock (see "Escalation"). Then carry on where the statuses say.
6. **Branch.** Create `build/<feature>` from TASKS `Base:` if it does not exist. It is the integration branch; package branches are `build/<feature>-Pn`.
7. **Cloud sessions** (only when packages run in sessions that clone from the remote rather than share this disk): `.scratch/` is gitignored, so they would not see the plan. Force-add `.scratch/<feature>/SPEC.md`, `TASKS.md` and the ADR drafts (`git add -f`), commit them on `build/<feature>` and push before W1. Statuses and the log stay yours to write; /pr removes `.scratch/` from the PR.

## Interfaces first

After W0 and before W1, a fresh subagent materializes the SPEC §17 domain interfaces (types, use cases, ports) exactly as signed, from `.scratch/<feature>/design/interfaces.patch` when /blueprint left one: bodies throw NotImplemented, typecheck passes, one commit of its own. Brief: [references/support-briefs.md](references/support-briefs.md). Then compare the committed signatures with §17 yourself, line by line; a difference is fixed now or escalated. Log `interfaces <sha>` and the file list. From here those signatures are frozen: changing one is an escalation, whoever asks.

## Run a wave

**Three levels of checks.** Per green slice: the **fast part**: the slice's tests (or the tests affected by the change, if the stack can select them), typecheck, lint, import rules. Per package, before the coder reports: the full `check` in the worktree, so a break is attributed to one package and fixed inside its zone before any merge. Per wave: `check` and build on the merged tip. The slow commands that §16 keeps out of `check` run per wave only.

Waves run in TASKS order. In a wave, start every `todo` package that is not waiting on a blocked one; packages run in parallel (several subagent calls in one turn), **at most three at a time** (more is hard to check and merge, and burns usage), while tester and coder of one package run in sequence. Start them in the background if the harness can, and handle each one as it returns: a blocker must not sit unread until the slowest package finishes.

1. **Worktree** from the integration tip, outside the repo: `git worktree add <path> -b build/<feature>-Pn build/<feature>`. Copy each untracked fixture listed in §16 from the main checkout. A copy that fails blocks the package; tell the owner.
2. **Tester.** Fresh subagent with [references/tester-brief.md](references/tester-brief.md). Status `testing`.
3. **Check the tester.** Its commit touches only test files in the zone and no interface file. Run the package's tests yourself at its sha: every test fails on an assertion or NotImplemented (a compile, import or fixture error is the wrong red), 0 skipped, every scenario of the package maps to a test or to a defect report, and every "No test" task has a reason (wiring, config, plain delegation: nothing independent to assert against). A defect report (untestable scenario, missing literal) is a design defect: escalate. Log the tester sha.
4. **Coder.** Fresh subagent with [references/coder-brief.md](references/coder-brief.md) and the tester sha. Status `coding`.
5. **Check the coder**, mechanically, trusting nothing in its report:
   - `git diff <tester-sha>..HEAD` over the test files is empty; `git diff <interfaces-sha>..HEAD` over the interface files is empty;
   - `git diff --name-only <tip>..HEAD` ⊆ the package's file zone plus its declared shared files;
   - the package's tests are green with 0 skipped, and `check` is green in the worktree;
   - the `Entry:` chain exists: follow it in the code from the entry point to the new behaviour.
   - a package with a `Keep/revert:` line: each kept commit names its before → after; write every attempt the coder reports, kept or reverted, where that line says.
   A failed check goes back to a fresh coder with the finding; a need outside the zone or the interfaces is an escalation. All green: status `ready`.

The coder may also come back with:
- **OBJECTION** (the test is wrong, with evidence): a fresh tester gets the objection and either fixes the test (new tester commit, redo step 3) or defends it with reasons; a fresh coder continues. Still disputed after that one round: escalate.
- **STUCK** (a red group will not go green): a fresh debugger ([references/support-briefs.md](references/support-briefs.md)), at most 3 per red group, each told what the previous ones ruled out; from the second one on, the stronger model. Then escalate.
- **BLOCKED** (zone, signature, a §24 "Ask first" item, an irreversible step not signed in SPEC, a SPEC ambiguity): escalate.

**W0 packages** keep the same checks with one change of shape: characterization tests are written by a tester and must pass on the current code; a `check` fix or a prefactoring is done by a coder with every existing test staying green; a code spike's result goes to the owner at once, as an escalation that blocks only the packages that depend on it; the rest of the wave goes on.

## End of wave

When every package of the wave is `ready` or blocked:
1. A **merger** subagent merges the `ready` packages into `build/<feature>` in TASKS order ([references/support-briefs.md](references/support-briefs.md)). It resolves mechanical conflicts in declared shared files; any other conflict means the slicing was wrong: that merge is aborted, the package is escalated, the rest merge.
2. On the merged tip run `check`, build and the slow commands from §16, with 0 skipped. This is where packages first meet; nothing inside a package substitutes for it.
3. Red: a fresh debugger on the integration branch, at most 3 per red group, then escalate. The next wave never starts from a red tip.
4. Green: statuses `done`, a log line with the tip sha, merged worktrees and branches removed. Tell the owner one line, by what the packages do: `Merged: coupon check at payment, coupon screen · checks ✓ · next: order history · waiting for you: —`.

## Escalation

Escalate on: a change to the signed design (signature, contract, scenario), a slicing error (file outside the zone, a semantic merge conflict, an untestable scenario), an irreversible or §24 "Ask first" step the SPEC does not already sign, the same red after 3 debuggers, a test disputed after one round, a SPEC ambiguity (CONFUSION / MISSING REQUIREMENT).

**At once.** A blocker is handled before you start or check anything else, never saved for the end of the wave.

1. **Say it, then try to refute it.** One line to the owner: what is stuck, and that you are checking whether the approved design already answers it. A fresh refuter ([references/support-briefs.md](references/support-briefs.md)) looks for the answer in SPEC, ADRs, `GLOSSARY.md` and the code. Refuted with a citation: log it and go on. Confirmed: it sharpens the question and the recommendation. One pass. If the recommendation changes an interface, typecheck the new signature in a throwaway worktree first.
2. **Start what is independent, then ask** through the question tool the moment the refuter returns: what is stuck and what it means for the result, the options, the recommendation. Background subagents keep working while the owner reads. Write the question, the options and later the answer under the package in TASKS as `Q-n`. Status `blocked: Q2`; every package depending on it per TASKS, or with an overlapping file zone, `waiting: P3`.
3. **Keep going.** The question holds only its package and those behind it. The rest of the wave runs and merges without it; independent packages of later waves start. No answer in the dialog, or no question tool: the question is already in chat; go on with the independent work, and end the turn only when everything left is blocked or waiting, with the open questions repeated.
4. **After the answer** (in this session, or with a rerun of /build): log it and unblock right away. An answer that changes the SPEC is written into its section and appended to §13 marked `(build Q-n)`; the owner's answer is the approval. The package resumes in its worktree and merges on its own, followed by `check` and build on the tip.

## Work added during the build

The owner asks for more, or a missing piece of work blocks progress: read [references/added-work.md](references/added-work.md) before appending anything.

## Statuses and the build log

Other commands only append packages to TASKS.md. Within it you write the package `Status:` lines, the escalation questions, the `owner` and `blocker` packages and `## Build log`; none of these reset `approved`. Subagents get absolute paths to SPEC and TASKS and read them only. Statuses: `todo → testing → coding → ready → done`, plus `blocked: Q-n`, `waiting: Pn` and `needs owner`. One log line per event:

```
2026-12-19 14:02 · W1 · P2 · tester · a1b2c3d · 7 red (assertion 5, NotImplemented 2), 0 skipped
2026-12-19 14:40 · W1 · P2 · coder · e4f5a6b · green, check ✓, entry: POST /coupons → applyCoupon
```

The statuses plus the log are the restart point: a fresh /build must be able to continue from them alone.

## Finish

When every package is `done`, or what remains is blocked:
1. `check` and build on the tip, 0 skipped.
2. **Definition of Done** for each package. Correctness: its AC met, reachable through `Entry:`, its tests fail without the change and pass with it, no regressions, the error and empty scenarios covered. Quality: intent-revealing names, no duplicated logic, no dead code or debug output, nothing outside the task, lint clean.
3. Remove the remaining worktrees of `done` packages, and report:
   ```
   BUILD <feature> · build/<feature> @ <sha> · packages done 5/6 · waiting for you: <what, in words>
   CHANGES: <per package: what now works, entry point>
   DIDN'T TOUCH: <areas deliberately left as they were>
   NOTICED BUT NOT TOUCHING: <issues seen outside the scope>
   CONCERNS: <risks, guesses, weak spots, escalation answers taken>
   Checks: check ✓ · build ✓ · 0 skipped
   Next: /review-code
   ```
4. **Stop.** Review, thresholds (§23), squash and the PR belong to later commands.

## Rationalizations

| Thought | Reality |
|---|---|
| "I'll write this small piece myself, it's faster" | Your context holds the plan for every package. Delegate; keep pointers. |
| "The coder's report says green" | Reports are claims. The diffs, the test run and the `Entry:` chain are the evidence. |
| "The test is obviously wrong, I'll let the coder adjust it" | A coder who edits tests grades its own work. Objection, fresh tester, one round. |
| "The tests pass in the package, so the wave is fine" | Packages first meet at the merge. `check` and build run on the merged tip. |
| "This package needs one file outside its zone" | That is a slicing error, and the next wave may be building on it. Escalate. |
| "The whole build waits for the owner's answer" | Only the blocked package and those behind it wait. |
| "I'll collect the questions and ask at the end of the wave" | Every hour of delay is work on a guess. Ask when it is confirmed. |
| "A test that passes at once saves time" | It proves nothing: the behaviour exists, or the test cannot fail. |
| "While I'm here, I'll fix this" | NOTICED BUT NOT TOUCHING. The diff stays the task. |

## Red flags

- `git add -A`, or a commit with files from outside the slice.

## Verification

- [ ] Each package: tester red for the right reason with 0 skipped; tests and interfaces unchanged by the coder; files ⊆ zone; `Entry:` chain followed; `check` green.
- [ ] Each wave: `check` and build green on the merged tip before the next wave.
- [ ] Every blocker was told to the owner when it appeared and asked as soon as it was confirmed.
- [ ] Statuses and the build log are current.
