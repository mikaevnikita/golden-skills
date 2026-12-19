# /pr

> Package: `golden`  ·  Invocation: owner command

After Gate 2 the accepted code has to reach colleagues who never saw `.scratch/`, the review rounds or the escalations. /pr squashes the accepted tip into one commit on a fresh branch, strips the workflow files, proves the tree is the one the owner accepted, and opens a self-contained **draft** PR. It is the last step on every path. It is not a gate: running it is the owner's consent to push one branch and open one draft PR.

## When to use

- /prove ended with `Status: accepted` and the PR should be opened.
- New commits were accepted after a fix and the open PR needs updating: rerun /pr.
- The PR body needs rewriting from the current sources.

**Not for:** accepting the work (/prove; /pr only warns when acceptance is missing); answering colleagues' review comments (out of scope); merging, marking ready for review or deploying (never); changing code after acceptance beyond trivial owner-approved debris (that goes back through /build or /fix).

## How it works

1. **Mode.** Feature (`TASKS.md` with design packages), bugfix (`DEBUG.md`) or small feature (mini-spec). The mode decides which sources feed the body.
2. **Entry.** Clean tree. The tip is the build branch tip; if `ACCEPTANCE.md` is missing, not accepted or names another tip, the skill warns and carries on. It squashes onto the merge-base and never rebases, since a rebase would change the accepted tree.
3. **Cleanup.** `.scratch/` is removed from the commit only; it stays on disk for /retro. ADRs, OpenAPI/ER files, the changelog and migrations are kept. Debug debris (prints, `[DEBUG-` markers, stray files) is listed with `file:line` and the skill stops for the owner: a trivial removal happens on the owner's "ок", anything bigger becomes a `TASKS.md` package, "leave it" continues.
4. **Squash.** In a temporary worktree: a new branch from the merge-base, one `type: <what>` commit whose body says why. The build branch is never rewritten. **Same tree:** the diff against the accepted tip may show only the cleanup. `check` and build run again on the squash commit; red pushes nothing.
5. **Body.** Written to `.scratch/<x>/PR.md`: what and why, a summary visual, contracts and migrations, merge danger (one-way or two-way door, blast radius), flag and rollback, how to verify, decisions, risks. The repo's own PR template takes priority. No `.scratch` paths, internal IDs or screenshots. Evidence is red to green: the test, the sha where it failed, green on the squash.
6. **Push and open.** `git push -u`, then `gh pr create --draft` (or `glab`). With no CLI or auth it prints the exact commands. A rerun force-pushes only if the remote branch holds just our single commit. It finishes with the URL, warnings and `Next: /retro`.

## Inputs and outputs

| Reads | Writes |
|---|---|
| `.scratch/<x>/ACCEPTANCE.md`, `SPEC.md` or mini-spec, `TASKS.md`, `DEBUG.md`, `PERF.md` | `.scratch/<x>/PR.md` (the body) |
| Accepted tip and merge-base; the diff | Branch `<x>` with one squash commit; a pushed draft PR |
| Repo PR template, recent PRs and commits (language, branch scheme) | CHANGELOG entry if the repo keeps one; a `TASKS.md` package for larger debris |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `pr` | Door and blast radius; short body with no preamble; evidence as a failing then passing run; the summary visual menu (pseudocode, trees, Mermaid) |
| Matt Pocock | `pr` (FAQ in `docs/engineering/pr.md`) | Fill the repo's PR template and put our sections under it |
| Matt Pocock | `implement-spec` | Open the PR as a draft |
| Addy Osmani | `git-workflow-and-versioning` | `type: …` commit message with a body explaining why; a changelog entry when the repo keeps one |

**Changed or left out:**
- Squashing on purpose, against Addy's "squashing destroys the narrative": the squash is exactly what Gate 2 accepted, and the build branch keeps the history for /retro.
- No screenshots in Evidence (Matt allows them).
- Code after acceptance changes only with the owner's word.
- No triage of review comments, no marking ready for review.
- Releases, semver and tags (Addy) left out: the agent does not ship releases.

## See also

- /prove — produces the accepted tip and `ACCEPTANCE.md` this skill reads.
- /retro — next, while the build is fresh; reads the untouched build branch and `.scratch/`.
- /build, /fix — run any package /pr appends for debris the owner wants removed.
