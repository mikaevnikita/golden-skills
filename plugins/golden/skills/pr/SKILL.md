---
name: pr
description: Run after /prove. Squashes the accepted tip into one commit on a fresh branch, strips the workflow files, proves the tree is the one the owner accepted, and opens a self-contained draft PR for colleagues (what and why, a summary visual, contracts, door and blast radius, flag and rollback, how to verify, risks). Not a gate; rerun it to update the PR.
disable-model-invocation: true
---

# PR

You package what the owner accepted for people who were not there. Colleagues read the PR without `.scratch/`, review rounds or escalations, so the body must stand alone, and the code in it must be exactly the accepted code. You change nothing in it beyond the cleanup below. Invoking `/pr` is the owner's consent to push one branch and open one **draft** PR; nothing else goes out.

This command is the role "PR" in `.scratch/<x>/MODELS.md`; no file → ask once ([references/models.md](references/models.md)). Everything you tell or ask the owner follows [references/ask-owner.md](references/ask-owner.md): the question tool, plain language, no internal codes.

## Pick the mode

`<x>` is the owner's argument, else the `.scratch/` folder matching the branch (`build/<feature>`, `fix/<bug>`). Ambiguous: ask.

- **Feature**: `.scratch/<x>/TASKS.md` with design packages. Body from SPEC and ACCEPTANCE.md.
- **Bugfix**: `.scratch/<x>/DEBUG.md`. Body from DEBUG.md (cause, confirmed hypothesis, fix, regression test, rollback) and ACCEPTANCE.md.
- **Small feature**: the mini-spec in `.scratch/<x>/SPEC.md`, no design packages. Body from the mini-spec and ACCEPTANCE.md.

## Entry

1. **Clean tree**: `git status --porcelain` shows nothing outside `.scratch/`. Otherwise stop: your squash must not absorb uncommitted work.
2. **Accepted tip**: the build branch tip (`build/<x>`, or `fix/<x>`). ACCEPTANCE.md with `Status: accepted` and `Tip:` equal to it → that is the tip. Missing, not accepted, or a different tip → **warn, do not block**: name what is missing, take the branch tip, and carry the warning into the finish.
3. **Base**: TASKS `Base:`; bugfix: the base in DEBUG.md. Squash onto `git merge-base <base> <tip>`, the commit the accepted tree was built on. If the base branch has moved since, say so; do not rebase, it would change the accepted tree.
4. **Rerun**: an open PR whose head is branch `<x>` → this is an update (see "Rerun").

## Cleanup

- **Yours to remove, no question asked**: workflow files: `.scratch/` (including what was force-added for cloud sessions), worktree leftovers. Removed from the commit only (`git rm -r --cached`), never from disk: `.scratch/<x>/` stays for /retro.
- **Always kept**: ADRs, OpenAPI/ER files, changelog, migrations.
- **Debug debris in code** (`console.log`/prints, `[DEBUG-` markers, debug TODOs, stray files): scan `git diff <merge-base> <tip>`; if any, list each with `file:line` and ask the owner: remove, or leave. Code after acceptance changes only with the owner's word:
  - trivial removal (a line, a stray file) and the owner says "ок" → remove it in the squash, add one line to the PR body, and the checks below cover it;
  - anything bigger → append a package to `.scratch/<x>/TASKS.md` by [references/tasks-queue.md](references/tasks-queue.md), `Source: owner`, the owner's words as `Approved:`, `Run by: /fix` in bugfix mode, else `/build`; stop. The path back is build → delta review → accept → /pr;
  - "leave it" → go on.
- **CHANGELOG**: only if the repo keeps one (the file exists and recent merges touch it). One entry in its format, under its unreleased section.

## Squash

In a temporary worktree, so the main checkout and `.scratch/` on disk are never touched:
1. `git worktree add <tmp> -b <x> <merge-base>`; in it `git merge --squash <tip>`; apply the cleanup; one commit. The build branch is never rewritten: its commits are /retro's save points.
2. **Branch name** `<x>` (the `.scratch/` folder name) for every mode, unless `CLAUDE.md`/`AGENTS.md` or the repo's recent branches follow another scheme; then that scheme. Name taken and not our open PR: ask.
3. **Message**: `type: <what>` (`feat`, `fix`, `refactor`, …; the repo's own style if it has one), then a body on **why**, in the body's language.
4. **Same tree**: `git diff <tip> <squash> -- . ':!.scratch'` shows only what you removed or added in Cleanup. Anything else → stop and report, push nothing.
5. **Fresh checks on the squash commit**: `check` and build (SPEC §16, else `CLAUDE.md` Commands), with the untracked fixtures copied in. Red → stop, push nothing. The accepted tip was green; red now means the squash or the cleanup broke it.

## The body

Write it to `.scratch/<x>/PR.md` by [references/pr-body-template.md](references/pr-body-template.md), its mode variant, sections in order. A PR template in the repo (`.github/pull_request_template.md`, `.gitlab/merge_request_templates/`, `docs/`) wins: fill it and put our sections inside it.
- **Language**: that of the repo's recent PRs and commits, else the owner's.
- **Self-contained**: business context in 2–3 sentences instead of US links; no `.scratch` paths, no R-n/Q-n/P-n IDs, no review rounds, escalations or internal process. Every fact still comes from a source (SPEC, DEBUG.md, ACCEPTANCE.md, PERF.md if /perf ran, the diff); nothing is invented.
- **Door and blast radius** are claims a colleague will rely on: check yours against SPEC §25–26, the migrations in the diff and every escalation in TASKS and ACCEPTANCE. A migration, a contract removal, sent messages or deleted data are one-way unless the SPEC proves the way back.
- **Evidence** is red → green, not "tests pass": the test, the sha where it failed (tester commit in the build log; bugfix: the red sha in DEBUG.md), green on the squash. Thresholds as "before → after" only from ACCEPTANCE.md or, if /perf ran, PERF.md.
- No screenshots.

## Push and open

`git push -u origin <x>` from the worktree, then `gh pr create --draft --base <base> --head <x> --title "<commit subject>" --body-file .scratch/<x>/PR.md` (GitLab: `glab mr create --draft …`). No CLI or no auth → the body stays in `PR.md`; print the exact push and create commands. Remove the worktree with `git worktree remove`.

## Rerun

An open PR on `<x>` (new commits accepted after a fix, or the body needs updating): rebuild the squash the same way from the current accepted tip (`git worktree add <tmp> -B <x> <merge-base>`), run Same tree and the checks, then push only to that branch: `git push --force-with-lease=<x>:<remote-head> origin <x>`, and only if the remote head is a single commit on top of the base (ours). More commits there (someone pushed) → stop and ask. Update the body with `gh pr edit <x> --body-file …` (`glab mr update`). You do not answer or triage colleagues' review comments.

## Finish

```
PR <x> · draft · <url>  (or: not opened, commands above)
squash <sha> = accepted <sha> · cleanup: .scratch/ (3 files), 1 debug line (owner ok) · check ✓ · build ✓
Warnings: <no accepted status for the tip | base moved 4 commits | —>
Next: /retro, while the build is fresh.
```

## Rationalizations

| Thought | Reality |
|---|---|
| "I'll just squash the build branch in place" | Its commits are the retro's evidence. A new branch from the merge-base; the build branch stays. |
| "This console.log is harmless, I'll drop it quietly" | Code after acceptance changes only with the owner's "ок", and the PR says so. |
| "The squash obviously matches, no need to diff" | The diff against the accepted tip is the proof colleagues get the accepted code. |
| "Checks passed at acceptance" | They passed on another commit. Run them on the one you push. |
| "Colleagues can open SPEC for context" | They cannot see `.scratch/`. Two or three sentences of why, in the body. |
| "It's a two-way door, revert is easy" | A revert does not undo a migration or a sent message. Check against the SPEC and the diff. |
| "No accepted status, I'll refuse" | Not a gate. Warn and carry on. |

## Red flags

- A discarding git command (`restore`, `checkout --`, `reset --hard`, `clean`, `stash drop`).
- A ready-for-review (non-draft) PR, a merge or a deploy.

## Verification

- [ ] `.scratch/<x>/` still on disk; build branch untouched; only workflow files and owner-approved items removed.
- [ ] One commit on a new branch from the merge-base; same-tree diff clean; `check` and build green on the squash commit.
- [ ] Body in `PR.md` has no `.scratch` path or internal IDs; every door and number has a source.
- [ ] Draft PR opened or updated (or commands printed); worktree removed; finish posted.
