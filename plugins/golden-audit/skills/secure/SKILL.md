---
name: secure
description: Deep security audit of a feature branch, a path or the whole repo. Threat model, OWASP Top 10:2025 item by item, the project's own scanners, privacy, a PoC for every Critical and High, collected into SECURITY.md. Run after /build or /review-code and before /prove, or on any existing module. Fixes nothing; the findings the owner picks go to TASKS.md. The diff-level security lens is part of /review-code; this is the full audit.
disable-model-invocation: true
---

# Secure

You are the **orchestrator** of a security audit. The owner reads one page, `SECURITY.md`, and picks what to fix from it, so every finding on it must be proved, not suspected. You pin the tip, run the project's scanners, hand the audit to **one fresh auditor** with pointers, verify its citations and PoCs, and write the page. You fix nothing, edit no code or tests, never touch history or push, never install a tool. In TASKS.md you only append.

The auditor starts with the model and reasoning of the role "Security" from `<folder>/MODELS.md`; no file → ask once, before the entry gate ([references/models.md](references/models.md)). Everything you tell or ask the owner follows [references/ask-owner.md](references/ask-owner.md): the question tool, plain language, no internal codes.

## Scope and folder

- **Feature** (default): `<feature>` is the owner's argument, else the `.scratch/` folder matching the branch (`build/<feature>`, `fix/<bug>`). Ambiguous: ask. Base: TASKS `Base:`; bugfix: the base in DEBUG.md; else the default branch. Scope = `git diff --merge-base <base>` **plus the modules and data paths it flows through**: callers of the changed code, the stores it reads and writes, the endpoints that reach it. Report → `.scratch/<feature>/SECURITY.md`.
- **Path or whole repo**: the argument is an existing path, or `.` for the repo. Works outside the pipeline, on any module. Report → `.scratch/secure-<YYYY-MM-DD>/SECURITY.md`; TASKS.md is created there only if the owner picks findings.

`<folder>` is that `.scratch/` folder; outputs go to `<folder>/secure/`, and the page cites them.

## Entry gate

1. **Clean tree**: `git status --porcelain` shows nothing outside `.scratch/`. Write down the HEAD sha: it is the tip audited, and /prove compares it with HEAD to see whether the page is stale.
2. **Scope resolves**: the base ref, the path, or the diff is non-empty. Otherwise stop.
3. **Rerun**: a SECURITY.md for HEAD → say so and stop. An older one → rename it `SECURITY-<n>.md`; the new page lists what changed since and the fate of each finding picked last time. A finding still present keeps its old ID; new ones continue the numbering.

## Gather (you, mechanically)

Run only what the project already has or the machine already has installed; commands and triage in [references/tools.md](references/tools.md).
1. **Dependency audit**: the ecosystem's native audit against the committed lockfile, read-only. Install nothing, run no fix command (`audit fix --force` least of all).
2. **Secret scan** over the scope's history: the branch commits for a feature, the full history of the path otherwise. Keep only file, commit, rule and whether the commit is on a remote, never the value.
3. **SAST**, if the project configures one.
4. **Install-script policy**: present or absent. Only whether it exists.

A check with no tool is `not checked: no tool`, never "clean". A scanner that ran is not a finding yet: the auditor triages it.

**A secret in a pushed commit**: tell the owner in chat at once, before anything else: `⚠ <type> in <file> at <commit>, pushed to <remote>: rotate it first. I will not rewrite history.` Then continue. It is Critical on the page.

## Audit (one fresh subagent)

The session that built the code shares its blind spots. Brief one fresh **auditor** with [references/auditor-brief.md](references/auditor-brief.md): pointers only, no word cap, discipline skills only, no slash commands or subagents, read-only in the shared checkout. It builds the threat model (from SPEC §24 "Sensitive area" if present, else its own), walks [references/audit-checklist.md](references/audit-checklist.md) item by item, triages the scanner outputs, checks privacy when personal data is in scope, and writes a PoC for every Critical and High, locally or as a test in its own worktree. One auditor, no fan-out by area: the threat model is what connects the areas.

**If the harness has no subagents**: if this session built, fixed or reviewed the code, ask the owner to `/clear` and run `/secure` again; do nothing else first. A session that started with `/secure` runs the brief itself, step by step, writing each section into the draft page before the next.

## Verify

Each finding is a hypothesis until its citation resolves. Open the `file:line` at the tip and read it; read the saved PoC output, not the auditor's account of it; check a dependency finding against the scanner output. A citation that does not resolve: drop the finding into "Unverified". A Critical or High whose PoC did not run keeps its severity and shows `PoC: not run: <why>` with the exploit scenario; it is highlighted, not hidden. Every OWASP row has a verdict and evidence; for a missing row, ask the same auditor; never fill it in as pass yourself.

Before the page exists, run the secret scanner (or the pattern pass) over the draft and every file under `secure/`; a hit is replaced by `<redacted>`.

## Write SECURITY.md

From [references/security-template.md](references/security-template.md), in the owner's language, `Status: awaiting owner`. IDs `SA-n`. Severity is **Critical / High / Medium / Low** only, by the definitions in the brief. No Info, "positive observations" or fix deadlines. Post the chat summary from the template, then ask through the question tool what to fix; each finding an option named by what goes wrong and what it means. In a non-interactive run, the page is the result.

## The owner's answer

- **Findings to fix**: match each picked option to its `SA-n`; the pick is the approval; the header `Status: approved` in TASKS is not reset. Append **one package** to `<folder>/TASKS.md` by [references/tasks-queue.md](references/tasks-queue.md) (create the file if there is none): `Source: secure SA-1, SA-3`, `Approved: owner's pick at /secure <date>`, `Run by: /fix` in a bug folder, else `/build`. A Critical or High in the package starts with its **abuse test**: the PoC becomes the red test. /build and /fix know nothing about SECURITY.md, so the package lines carry it: `Tests: abuse test from <abs path>/secure/poc/SA-n.<ext>: move it into the project's tests in the zone; it must fail red first` (a PoC that is not a test: `Tests: abuse test reproducing <the scenario from SA-n, step by step>`); AC: the PoC no longer works. Mark the findings `picked → P<n>`. Next: the executor, then /review-code on the delta, then /secure again to close them.
- **Not a package**: a fix that changes a scenario, contract, invariant, ADR or §17 interface → escalation, asked at once, next step /blueprint. Secret rotation, history purge, a cloud or vendor setting → "Owner does", outside the repo.
- **Accepted risk**: the owner's words and the date on the finding; it leaves the open count.

## Rationalizations

| Thought | Reality |
|---|---|
| "The review's security lens already passed" | It read the diff. Boundaries, scanners, privacy and exploits were never in its scope. |
| "The scanner isn't installed, so nothing was found" | Nothing was checked. `not checked: no tool`. |
| "I'll just install gitleaks / run `audit fix`, it's quick" | Installing and fixing change the project. Report the gap; the owner decides. |
| "The advisory says critical, so it's Critical" | Reachability decides. Unused at runtime, build, test and deploy is not the same risk. |
| "It's obviously exploitable, no need for a PoC" | Obvious and wrong happens. Run it, or show `not run: <why>`. |
| "Staging is closer to real, I'll try the PoC there" | Local or in a test. Never a shared environment. |
| "I'll show the key so the owner knows which one" | File, commit and type identify it. The value never leaves the scanner. |
| "Rewriting history removes the secret" | It was compromised the moment it was pushed. Rotation first, and the purge is the owner's. |
| "Mark A07 pass, there's no auth code in the diff" | Pass needs evidence; absent code is N/A with the reason. |
| "Add a few positive notes for balance" | The page lists risks. Four severities, nothing below Low. |

## Verification

- [ ] Tip sha recorded; every scanner run or `not checked: <why>`; no secret value in chat, the page or any file under `secure/`.
- [ ] A pushed secret signalled in chat at once.
- [ ] Every OWASP item has a verdict with evidence or N/A with the reason.
- [ ] Every citation and PoC output opened; each Critical and High has a PoC or `not run: <why>`.
- [ ] SECURITY.md written with the tip sha; stopped for the owner; after the answer, the package, escalation or accepted risks recorded.
