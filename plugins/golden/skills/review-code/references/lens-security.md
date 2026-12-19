# Lens: Security (triggered)

Question: **what can an attacker do with this diff?** A diff-level pass: what this change exposes. The full audit (threat model of the system, SAST, privacy) is /secure, if installed. Focus on exploitable issues, not theoretical ones.

## Start from trust boundaries
List where untrusted data enters the changed code: requests, uploads, webhooks, third-party responses, LLM output, files and env values written by processes you do not control. Name the assets in reach (credentials, personal data, payment data, admin actions, money movement). For each boundary run STRIDE: Spoofing, Tampering, Repudiation, Information disclosure, Denial of service, Elevation of privilege. SPEC §24 "Sensitive area", if present, is the signed map: check the diff against it.

## Checklist
1. **Input**: validated at the boundary with allowlists; lengths and ranges bounded; parameterized queries (no string-built SQL/NoSQL/shell/LDAP); output encoded (no raw `innerHTML`); uploads limited by type, size and content; redirects allowlisted; server-side fetches of user URLs allowlisted, private IPs blocked (SSRF); paths from data resolved and confined to an allowed root before delete/move/overwrite.
2. **Authentication and authorization**: every protected endpoint checks auth; every resource access checks ownership or role (IDOR); admin actions check admin; tokens validated (signature, expiry, issuer); reset tokens time-limited and single-use; rate limits on auth endpoints; cookies `httpOnly`, `secure`, `sameSite`.
3. **Secrets and data**: no secrets in code, config committed, logs or error bodies; sensitive fields excluded from responses and logs; errors generic to the user (no stack, SQL, internals); personal data collected for a stated purpose and minimized.
4. **Configuration**: CORS restricted to known origins; security headers not weakened; least privilege for new service accounts and keys.
5. **Dependencies** (lockfile changed): each new package needed, maintained, licensed compatibly, not a typosquat; audit output from the checks has nothing high or critical; install scripts reviewed; the lockfile diff matches the manifest change; upgrades read against their changelog.
6. **Third parties**: webhook signatures verified; OAuth with PKCE and state; third-party scripts with integrity hashes.
7. **LLM features**: model output treated as untrusted (never into eval, SQL, shell, HTML, paths); permissions enforced in code, not in the prompt (prompt injection); no secrets or cross-tenant data in the context; tool permissions scoped, destructive actions confirmed; token, rate and loop limits set.
8. **Failure**: fails closed; every error path handled; no security control disabled as a "fix".

Cite OWASP Top 10:2025 (`A01:2025` …) or the LLM Top 10 (`LLM01` …) where a finding maps.

## Labels and proof
Use the review labels: remotely exploitable, data breach or full compromise → Critical; exploitable under some conditions, significant exposure → Required; limited impact or defence in depth → Optional. Every Critical and Required finding carries an exploit scenario (the request or input and what the attacker gets) and the specific fix. Never propose disabling a control.
