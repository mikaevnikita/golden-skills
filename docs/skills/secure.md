# /secure

> Package: `golden-audit`  ·  Invocation: owner command

A full security audit of a feature branch, a path or the whole repo. The security lens in /review-code reads only the diff; /secure builds a threat model, walks the OWASP Top 10:2025 item by item, runs the project's own scanners, checks privacy and proves every Critical and High finding with a PoC. The result is one page, `SECURITY.md`, from which the owner picks what to fix. It is optional: on any path it runs after /build or /fix and /review-code, before /prove, and it also works on any module outside the pipeline. It fixes nothing.

## When to use

- The feature touches a sensitive area (SPEC §24): auth, payments, personal data, external input.
- Before /prove, when the design flagged security.
- To audit an existing module or the repo (`/secure src/billing`, `/secure .`).
- After a fix package from /secure, to close the findings.

**Not for:** a diff-level security read (/review-code); fixing findings (/build or /fix runs the package); "why does this break" (/diagnose).

## How it works

1. **Scope.** Feature mode: the diff from the merge-base plus the callers, stores and endpoints it flows through; report in `.scratch/<feature>/SECURITY.md`. Path mode: the given path or `.`; report in `.scratch/secure-<date>/`.
2. **Entry gate.** Clean tree; the HEAD sha is recorded so /prove can tell whether the page is stale. A rerun keeps old finding IDs and tracks the fate of each one picked last time.
3. **Gather.** This session runs, read-only, the dependency audit, a secret scan over the scope's history, SAST if configured, and a check that an install-script policy exists. It installs nothing; a missing tool is `not checked: no tool`. A secret in a pushed commit is reported in chat at once ("rotate it first"); history is never rewritten.
4. **Audit.** One fresh subagent builds the threat model, walks the checklist, triages scanner output, checks privacy and writes a PoC for each Critical and High, locally or as a test in its own worktree. Without subagents, a session that built or reviewed the code asks the owner to `/clear` and rerun.
5. **Verify.** Every `file:line` and PoC output is opened. Unresolved citations go to "Unverified"; a PoC that did not run shows `not run: <why>` and keeps its severity. No secret value reaches the page.
6. **Write and stop.** `SECURITY.md` with IDs `SA-n` and four severities (Critical, High, Medium, Low); the session waits for the owner.
7. **Owner's answer.** Picked findings become one package appended to `TASKS.md` for /build or /fix; a Critical or High starts with its PoC as the red abuse test. A fix that changes the design escalates to /blueprint; rotation and vendor settings are "Owner does"; accepted risks are recorded with the owner's words and date.

## Inputs and outputs

| Reads | Writes |
|---|---|
| The diff or path, SPEC §24, base from `TASKS.md`/`DEBUG.md`, scanner output, git history | `SECURITY.md`, scanner outputs and PoCs under `secure/`, one package appended to `TASKS.md` |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | — | — |
| Addy Osmani | `security-and-hardening` | Threat model first (trust boundaries, STRIDE); native dependency audit against the lockfile with reachability triage, no `--force`; privacy checks; install-script policy; Always / Ask first / Never and hardening patterns in `references/` |
| Addy Osmani | `security-auditor` (agent) | OWASP Top 10 as the baseline (plus the LLM Top 10 when an LLM is in scope); a PoC for Critical and High; the severity scale minus Info |

**Changed or left out:**
- No Info level, "positive observations" or per-severity action column: noise.
- No install-script setup process; only whether a policy exists.
- No separate `security` discipline: constraints live in SPEC §24.
- Never fixes: findings go through the owner's pick into `TASKS.md`.

## See also

- /review-code — diff-level security lens.
- /perf — the matching performance audit.
- /prove — shows open findings at acceptance.
