# Where things go

Pick the place where the fix costs least and holds best. From strongest to weakest:

1. **A check** fails; prose cannot. Mechanical rules live here.
2. **`REVIEW.md` / `CODING_STANDARDS.md`** are read by the reviewer, who has a diff and little context pressure, so there is room to apply them.
3. **`CLAUDE.md` / `AGENTS.md`** load into every session, relevant or not, and go stale as the code moves. Only what passes the line test.
4. **Docs** cost nothing until a pointer fires.
5. **Skills** carry a process or a user-invoked command.

**Implementation vs review.** The implementer has the most context pressure (it explores, writes, debugs); the reviewer gets a diff. So standards are enforced at review. /build's agents also read `CODING_STANDARDS.md` once before a package, so they do not learn the rules at the end; short house rules sit in `CLAUDE.md`.

## `check`

One aggregate command: lint, typecheck, tests, architectural import rules, the domain coverage threshold. Every skill runs it after each green step and before "done". Its requirements:
- runs from a fresh clone (no state left on the author's machine);
- fast, about two minutes; anything slower is its own named command (SPEC §16), not a flag;
- ends with a short list of what failed;
- exits non-zero on any failure.

Order inside it, fast first: format and lint → typecheck → import rules → unit tests → build → integration. A new rule enters `check` only after it ran **green on the current code and red on the session's example**.

Pre-commit hooks and CI jobs are other homes for the same commands; choose the one the repo already has. A CI job runs in the same order (lint → typecheck → unit → build → integration → E2E → dependency audit → bundle size): cheap failures first. When CI fails, the agent gets the failing job's own output (`gh run view <id> --log-failed`, the job log), not a summary; it fixes, runs `check` locally, pushes again. An agent that could not see CI output is an information-access finding. Setting up CI itself is out of scope.

## `CLAUDE.md` / `AGENTS.md`

At most ~40 lines. **Line test**: without this line the agent errs from the first step, and no tool catches it. Every rule says "…because …"; no ALL-CAPS MUST or IMPORTANT: the reason does the steering, capitals only shout. When both files exist, one is the source and the other points to it.

```markdown
# <project>

## Commands
- `check`: <cmd> — run after every green step and before "done"; non-zero on any failure
- Run from a fresh clone: <install> → <env: cp .env.example .env> → <migrate/seed> → <start> → <url/port>
- One test file: <cmd> · slow suite: <cmd> (per wave and at review, not in check)

## Architecture
- Layers <a → b → c>; <domain> imports nothing from <infra>, because … (enforced by <rule> in check)
- Domain coverage threshold lives in <config file>

## Not used
- <library or approach>, because …

## How we work
- Work in a worktree; feature notes in `.scratch/<feature>/` (gitignored)
- Terms: `GLOSSARY.md`; decisions: `docs/adr/`; detailed rules: `CODING_STANDARDS.md`
- Ask before changing <X>, because …
- Risky paths: `src/auth/`, `src/payments/`, `migrations/` — a change here gets full acceptance

## Behaviour
- <only the rules the model actually breaks without them; each with its because>
```

The `Behaviour` block holds at most four rules in the spirit of: do not guess, ask; the minimal change; touch only what the task needs; done = `check` green + the acceptance criteria. Keep a rule only when a session shows the model erring without it.

The **run recipe** is what /prove's walker launches the app with; the **risky paths** decide its risk level (and /diagnose's escalation zone). The list of risky paths is proposed by the retro and confirmed by the owner.

**Not here**: general good practice (the model knows it), anything mechanical (→ `check`), process (→ skills), terms (→ `GLOSSARY.md`), decision history (→ ADRs), anything a config file, a script name or `--help` already says.

## `CODING_STANDARDS.md`

The owner's and the team's detailed rules: conventions with examples, smells to flag. Created by the first judgement-call finding. Read by /review-code's Standards lens (mandatory) and by /build before each package. One rule per entry:

```markdown
### <rule as a positive statement>
Because <reason>. 
Good: <short snippet> · Bad: <short snippet>
```

Past ~1000 lines, move areas into docs and leave pointers. Another standards doc the repo keeps (`CONTRIBUTING.md`) works the same way: add to it rather than start a second.

## `REVIEW.md` (repo root)

Rules for any reviewer: /review-code's lenses read it, and so do the built-in `/code-review` and Code Review. The retro writes two kinds of lines:
- `Worst failure here = <what>`, per area ("Worst failure here = a charge applied twice"). /review-code's lenses weigh findings in that area by it.
- `When <X> changes, check <Y>` ("When `schema.prisma` changes, check the seed script and the OpenAPI file").

A recurring bug with no tool that can see it lands here as a line.

## Docs

Reference reached by a pointer. Look for an existing doc before writing a new one; the pointer's wording decides when it is read ([steering-style.md](steering-style.md)).

## Skills

For a process or a user-invoked command. A model-invoked skill's description is always in context: worth it only when the agent must reach it on its own. Edits follow steering-style.md.

## Optional enforcement layer

Mechanical backstops in the agent harness, for when the agent keeps doing an irreversible or forbidden thing. Proposed like any candidate, applied only when the owner picks it; project (`.claude/settings.json`) or local settings is the owner's choice. Skills never depend on it: they work the same without it.

- **Deny rules** for irreversible commands and for reading secrets:
  ```json
  { "permissions": { "deny": [
    "Bash(git reset --hard:*)", "Bash(git clean:*)", "Bash(git push --force:*)", "Bash(rm -rf:*)",
    "Read(./.env)", "Read(./.env.*)", "Read(./secrets/**)"
  ] } }
  ```
- **No edits** to the acceptance tests, the hooks and the `check` script: `"Edit(./tests/acceptance/**)"`, `"Edit(./.claude/hooks/**)"`, `"Edit(./scripts/check.sh)"` in the same `deny` list.
- **Stop hook on `check`**: while `check` is red, exit 2 sends its failure list back to the agent instead of letting it stop; after 3 blocked attempts it lets the agent stop and report, so a hard failure cannot loop forever.
  ```sh
  #!/bin/sh
  # .claude/hooks/check-on-stop.sh
  sid=$(jq -r .session_id)
  n_file="${TMPDIR:-/tmp}/check-on-stop-$sid"; n=$(cat "$n_file" 2>/dev/null || echo 0)
  [ "$n" -ge 3 ] && exit 0
  out=$(<check command> 2>&1) && { rm -f "$n_file"; exit 0; }
  echo $((n + 1)) > "$n_file"; printf '%s\n' "$out" | tail -n 40 >&2; exit 2
  ```
  `{ "hooks": { "Stop": [ { "hooks": [ { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/check-on-stop.sh" } ] } ] } }`

Other harnesses have their own equivalents; use them if they exist, skip the layer if not.

**Outside this skill**: auto mode, sandboxing, cloud environments, CODEOWNERS and branch protection are environment setup the owner does once. If a moment points at one, name it to the owner in a line; it is not a candidate.
