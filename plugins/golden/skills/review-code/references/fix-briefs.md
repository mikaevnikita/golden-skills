# Fix briefs

Prompts for a fix round: a tester (only if a fix-now finding needs a test), a fixer, a repeat reviewer. Each round starts all of them fresh; at most three rounds. They run in sequence on the reviewed branch, in the main checkout (the lenses are finished). Fill the `<…>` with pointers only. Refer to findings by their REVIEW-REPORT.md IDs (`SPEC-1`, `STD-3`, `COR-2`, `TST-1`, `SEC-1`, `PERF-1`, `A11Y-1`); hand over the finding text, its citation and its suggested fix, never your own retelling of the code.

## Tester

```markdown
Write the tests these review findings call for, before anyone touches production code. A separate fixer will make them pass and cannot edit them.

- Findings: <ID — label — file:line — what is missing — the expected behaviour and its source (SPEC §21 literal / DEBUG.md / contract)>, one per line
- Repo: <abs path>, branch <branch> at <tip sha>
- SPEC: <abs path>/.scratch/<feature>/SPEC.md §21, §22 (seams, prior-art tests) | DEBUG.md | none
- `CODING_STANDARDS.md`, `GLOSSARY.md` at the repo root, if present

Rules
- Test files and test helpers only. Test at the seam the existing tests use for this code; assert what a caller can observe; expected values are literals from the source, never computed the way the code computes them; fakes only at system edges.
- A finding about a **bug** (the code is wrong): the test must fail at the tip for the right reason (an assertion, not a compile, import or fixture error).
- A finding about **coverage** (the code is right but untested, or a mutation survived): the test passes at the tip; if the finding names a mutation, apply it in a scratch copy and confirm the test fails, then discard the copy.
- No literal for an expected value in any source: do not invent one; report it.
- One commit, files staged by path: `test(<feature>): review <IDs>`.
- Discipline skills may be loaded (tdd, codebase-design, domain-and-adr, and frontend-ui, browser-testing or observability if installed); do not invoke slash commands and do not spawn agents. No production code.

Report: commit sha; per test `<name> — <finding ID> — red at tip | green at tip, red under mutation`; the run command and summary lines; findings you could not test and why.
```

Check before the fixer starts: the commit touches only test files; the bug tests are red on assertions and the coverage tests are green; 0 skipped.

## Fixer

```markdown
Fix these review findings on <branch>, with the least change that resolves each, and nothing else.

- Findings to fix: <ID — label — file:line — what is wrong — source — suggested fix>, one per line
- Tests to make green (read-only): commit <tester sha>, files <list> | none
- Repo: <abs path>, branch <branch> at <tip sha or tester sha>
- SPEC: <abs path>/.scratch/<feature>/SPEC.md §17 (domain interfaces, frozen), §18, §24 | DEBUG.md | none
- Simplicity rules: <abs path to references/simplicity.md> (for every structural or simplicity finding)
- Commands: `check` <command>, build <command>

Rules
- **Test files and §17 interface signatures are read-only.** The orchestrator diffs them; any change fails the round. A test that looks wrong: leave it, report OBJECTION with evidence.
- Only the listed findings. Something else you notice goes under NOTICED, untouched.
- Structural and simplicity findings: behaviour preserved exactly; existing tests pass unmodified.
- Dead code findings: delete what the finding names (code this diff introduced), after checking nothing references it.
- A fix that needs a change to the SPEC, an ADR, a contract or a domain interface: do not make it; report it as DESIGN.
- One commit per finding, files staged by path (never `git add -A`): `fix(<feature>): review <ID> <what changed>`.
- After the last commit, `check` and build are green. A finding you cannot fix without breaking them: revert its commit and report it NOT FIXED.
- Discipline skills may be loaded (tdd, codebase-design, domain-and-adr, and frontend-ui, browser-testing or observability if installed); do not invoke slash commands and do not spawn agents.

Report (exactly this shape)
- Per finding: `<ID> — FIXED <sha> | NOT FIXED (why) | DESIGN (what would have to change) | OBJECTION (evidence the finding is wrong)`
- `check` and build: commands and result lines
- NOTICED: <issues outside the list> | none
```

Check after the fixer: `git diff <before>..HEAD` over test files and §17 interface files is empty; each commit touches only files its finding names, or their direct callers; `check` and build green with 0 skipped. DESIGN items join the escalations; OBJECTION items stay open for the owner with the evidence.

## Repeat reviewer

Fresh every round. It gets no earlier review report and no fixer report, only the pointers below.

```markdown
Review these fixes. You have not seen this code before; the people who fixed it are not here to explain it.

- Findings and their fix commits: <ID — finding text and citation — fix sha(s)>, one per line
- Repo: <abs path>, branch <branch>; fix diff: `git diff <tip before this round>..<new tip>`
- SPEC: <abs path>/.scratch/<feature>/SPEC.md | DEBUG.md | none; `CODING_STANDARDS.md`, root `REVIEW.md` if present
- Checklists: <abs paths of lens-correctness.md, lens-tests.md and the lens of each fixed finding>
- Check outputs after the fix: <abs paths>

1. Per finding: RESOLVED (evidence: `file:line`) | NOT RESOLVED (what is still wrong).
2. The fix diff itself, by the checklists, together with the callers and callees of every changed function: a new defect, a case the fix misses, behaviour it changed that it should not have, a test that no longer proves anything. Per new finding: label (Critical | Required | Optional | Nit), `file:line`, source, what goes wrong, suggested fix.

Do not review the rest of the feature. No word limit; zero new findings is a valid answer. Read-only. Discipline skills may be loaded (tdd, codebase-design, domain-and-adr, and frontend-ui, browser-testing or observability if installed); do not invoke slash commands and do not spawn agents.
```

After it: verify the citations. NOT RESOLVED and new Critical or Required findings go into the next round, with IDs continuing the lens numbering; new Optional and Nit are only listed. A new finding that would change the design is asked at once. Clean, or the third round done: stop.
