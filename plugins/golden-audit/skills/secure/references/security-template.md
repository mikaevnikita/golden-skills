# SECURITY.md template

Write `<folder>/SECURITY.md` in the owner's language, keeping these headings and the header fields: /prove reads `Tip audited` (to see whether the page is stale) and the `Open:` line (to see open Critical and High). Findings are `SA-n`, Critical first. A finding is **open** while its status is `open` or `picked`; `accepted risk` and `fixed` leave the count.

```markdown
# SECURITY: <feature | path | repo>

Status: awaiting owner | answered <date> · Date: <YYYY-MM-DD> · Tip audited: <sha>
Scope: branch diff <base-ref>@<sha>..<sha> + flows through <modules> | path <path> | whole repo
Threat model: SPEC §24 Sensitive area | built by the auditor (§24: Not needed: <reason> | no SPEC)
Previous audit: SECURITY-<n>.md (tip <sha>) | none

## Summary
Open: Critical <n> · High <n> · Medium <n> · Low <n> · Accepted risks: <n>
⚠ Pushed secrets: SA-<n> <type> in <file> at <commit> — rotate first | none
Not checked: <dependency audit: no tool | SAST: none configured | …> | nothing
Unverified (dropped, citation did not resolve): <n>

| ID | Severity | Title | Where | OWASP | PoC | Status |
|---|---|---|---|---|---|---|
| SA-1 | Critical | Any user can read any invoice | src/invoices/get.ts:31 | A01:2025 | ✓ secure/poc/SA-1.test.ts | open |
| SA-2 | High | Webhook signature not verified | src/hooks/stripe.ts:12 | A08:2025 | not run: no local Stripe fixture | open |

## Findings

### SA-1 · Critical · <title>
- Where: `file:line` · OWASP: A01:2025 · pre-existing: no
- What: <the flaw>
- Impact: <what an attacker gets, and who the attacker is>
- PoC: `<command or test>` → <result line> (secure/poc/SA-1.test.ts, secure/poc/SA-1.txt) | not run: <why> — scenario: <steps>
- Fix: <the specific change> (pattern: hardening-patterns.md#<section>) · design change: no
- Status: open | picked → TASKS P<n> | accepted risk: "<owner's words>" <date> | fixed at <sha> (PoC no longer works: secure/poc/SA-1.txt)

## Threat model
Assets: <credentials, personal data, payment data, admin actions, …>

| Boundary | Untrusted input | Authenticated as | S | T | R | I | D | E |
|---|---|---|---|---|---|---|---|---|
| POST /invoices/:id | path id, body | customer session | ok | ok | ok | SA-1 | ok | SA-1 |
Boundaries not in §24: <list> | none

## OWASP Top 10:2025
| Item | Verdict | Evidence or reason |
|---|---|---|
| A01 Broken Access Control | fail | SA-1 |
| A02 Security Misconfiguration | pass | helmet at src/app.ts:14; CORS list at config/cors.ts:3 |
| A03 Software Supply Chain Failures | … | |
| A04 Cryptographic Failures | | |
| A05 Injection | | |
| A06 Insecure Design | | |
| A07 Authentication Failures | N/A | no auth code in scope; session handled upstream by <x> |
| A08 Software or Data Integrity Failures | | |
| A09 Security Logging and Alerting Failures | | |
| A10 Mishandling of Exceptional Conditions | | |

## OWASP LLM Top 10 (2025)
<the same table, LLM01–LLM10> | N/A: no LLM in scope

## Privacy
| Item | Verdict | Evidence or reason |
|---|---|---|
| Classification | | |
| Minimisation | | |
| Retention | | |
| Deletion and export | | |
| Consent and DPA | | |
<or: N/A: no personal data in scope>

## Tools
| Check | Tool and command | Result | Output |
|---|---|---|---|
| Dependencies | `npm audit --json` | 2 high: 1 reachable (SA-4), 1 dev-only, unreachable (SA-7 Low) | secure/deps.txt |
| Secrets | `gitleaks git --redact …` | 1 hit: SA-3 (pushed) | secure/secrets.json |
| SAST | — | not checked: no SAST configured | — |
| Install-script policy | — | absent (SA-8) | — |

## Not checked
- <item> — <why: no tool | offline | needs an environment we lack | no launch recipe>

## Changes since previous audit
(rerun only)
- Code changed since <sha>: <diffstat line>
- Picked last time: SA-1 → fixed at <sha> (PoC fails: secure/poc/SA-1.txt) · SA-3 → still open · SA-5 → not reachable any more (<why>)

## Owner's decision
<written after the answer>
Fix: SA-1, SA-3 → TASKS.md P<n> — next: /build | /fix, then /review-code (delta), then /secure
Owner does (outside the repo): <rotate the key from SA-3; purge history if wanted>
Escalations: <SA-n → /blueprint>
Accepted risks: <SA-n, the owner's words>
```

## Chat summary

```
SECURITY: <feature | path> at <sha> — .scratch/<folder>/SECURITY.md
Open: Critical <n> · High <n> · Medium <n> · Low <n>
⚠ <pushed secret: rotate first> (only if any)
Worst: <what an attacker can do → what it costs you> (proved | not run)
Not checked: <list> | nothing
```

Then the question: what to fix, what to accept as a risk, or nothing.
