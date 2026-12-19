# What /fix writes

You write in two files only: the `## Fix` and `## Fix attempts` sections and the `Status:` line of `.scratch/<bug>/DEBUG.md`, and the package statuses and `## Build log` of `.scratch/<bug>/TASKS.md` (plus the attempts log a package's `Keep/revert:` line names). Everything else in them is read-only: the cause, the approach and the gate belong to /diagnose and the owner.

## DEBUG.md

Every attempt, green or not, gets a row as soon as it is judged; /retro and a returning /diagnose read them.

```markdown
## Fix attempts
| # | Date | Change | Result | Verdict |
|---|---|---|---|---|
| 1 | 2026-12-20 | guard the empty cart in `applyCoupon` (src/cart.ts:41) | regression test green; suite: 2 red in coupon.spec | reverted |
| 2 | 2026-12-20 | compute the discount after the empty check (src/cart.ts:38) | test green, original scenario gone, suite/build/typecheck ✓ | kept a1b2c3d |
```

When the package is done, `Status: fixed <YYYY-MM-DD>` and:

```markdown
## Fix
- Commit: <sha> `fix(<bug>): <cause>`
- Change: <what, `file:line`, why at this place>
- Confirmed hypothesis held: H<n> — <one line>
- Green: `<test command>` at <sha> · original scenario no longer reproduces: <output line>
- Checks: suite ✓ · build ✓ · typecheck ✓ (<output files under .scratch/<bug>/fix/>)
```

Sent back after three attempts: `Status: cause in doubt <YYYY-MM-DD> → /diagnose`, and a line under `## Fix attempts`: what all three showed about the cause (which prediction failed).

A later package (acceptance remark, security or perf finding) adds one line per kept commit under `## Fix`: `- P<n> (<source>): <sha> <what>`.

## TASKS.md

Statuses of `Run by: /fix` packages: `todo → fixing → done`, plus `blocked: <why> → <next step>`. One log line per event under `## Build log`:

```
2026-12-20 10:02 · P1 · entry · red at 9f8e7d6 with "Expected 90, got NaN" · test unchanged
2026-12-20 10:31 · P1 · attempt 2 · a1b2c3d · green, original scenario gone, suite ✓ build ✓ typecheck ✓
2026-12-20 10:32 · P1 · done
```

The statuses plus the log are the restart point: a fresh /fix continues from them alone.
