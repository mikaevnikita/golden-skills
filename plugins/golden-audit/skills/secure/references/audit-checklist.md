# Audit checklist

What the auditor walks, in this order. Every item ends with a verdict: **pass** (with `file:line` showing the control), **fail** (a `SA-n`), or **N/A** (with the reason: "no auth code in scope" is a reason, silence is not). Cite OWASP items with the year (`A01:2025`): the 2021 edition numbers several of them differently.

## 1. Threat model

1. **Trust boundaries**: every place where data written by someone you do not control enters the scope: HTTP requests, form fields, uploads, webhooks, third-party API responses, queue messages, **LLM output**, and the local values that look internal: another process's command line or environment, filenames on a shared volume, a path in a job payload. Trust follows who *wrote* the value, not which channel delivered it.
2. **Assets**: what is worth stealing or breaking: credentials, personal data, payment data, admin actions, money movement, other tenants' data.
3. **STRIDE per boundary**:

| Threat | Ask |
|---|---|
| **S**poofing | Can someone act as another user or service here? |
| **T**ampering | Can data be altered in transit, at rest, or on its way into a query, command or path? |
| **R**epudiation | Can a security-relevant action be denied later (no audit trail)? |
| **I**nformation disclosure | Can data leak: responses, errors, logs, caches, other tenants? |
| **D**enial of service | Can it be overwhelmed: unbounded input, no rate limit, no timeout, unbounded loops? |
| **E**levation of privilege | Can a user gain rights they should not have? |

SPEC §24 "Sensitive area" is the map the owner signed: start from it, confirm each boundary and asset against the code, and list the boundaries the code has that §24 does not.

## 2. OWASP Top 10:2025

**A01 Broken Access Control** (includes SSRF)
- Every protected endpoint checks authentication; every resource access checks ownership or role (IDOR); admin actions check admin, server-side.
- API keys and service accounts scoped to the minimum.
- Server-side fetches of user-influenced URLs: scheme and host allowlisted, all resolved addresses checked against private and reserved ranges (`169.254.169.254` first), redirects off; DNS rebinding closed on high-risk surfaces.
- Redirects to user-supplied URLs allowlisted (open redirect).
- Destructive file operations on a path from data: symlinks resolved, target under an allowlisted root, at least one level below it, ownership evidence read before the call.

**A02 Security Misconfiguration**
- Security headers present (CSP from `default-src 'self'`, HSTS, `nosniff`, frame options, referrer policy) and not loosened.
- CORS: explicit origin list from configuration; never `*` with credentials.
- Debug modes, default credentials, sample endpoints, directory listing off in production config.
- Least privilege for new service accounts, keys, buckets, database roles.

**A03 Software Supply Chain Failures**
- The dependency audit triaged by reachability (tools.md §1).
- One authoritative lockfile per installation boundary; CI installs frozen and never rewrites it.
- New dependencies: needed, maintained, provenance, not a typosquat; registry signatures verified where the manager supports it.
- An install-script policy exists (presence only, tools.md §4).

**A04 Cryptographic Failures**
- Passwords hashed with bcrypt (≥ 12 rounds), scrypt or argon2; nothing reversible.
- HTTPS for every external call; TLS verification never disabled.
- Secrets from the environment or a secret store, none in code or history (tools.md §2).
- Sensitive data encrypted at rest where the regulation or the SPEC requires it; backups too.
- Tokens and IDs that must be unguessable come from a CSPRNG.

**A05 Injection**
- SQL, NoSQL, shell, LDAP, template and path built from parameters, never by concatenating input.
- Output encoded by the framework; raw HTML only through an allowlist sanitizer.
- Input validated at the boundary with a schema: allowlisted shape, lengths, ranges, enums, formats; downstream uses only the parsed value.
- Uploads: type allowlisted, size capped, content checked (magic bytes) where it matters.

**A06 Insecure Design**
- The threat model above has no boundary without a control.
- Abuse cases exist next to the use cases for the sensitive flows (a test that tries the misuse).
- Business-logic limits: quantities, amounts, state transitions, replay, race on money or stock.

**A07 Authentication Failures**
- Session cookies `httpOnly`, `secure`, `sameSite` lax or strict, bounded lifetime; session id rotated on login.
- Tokens validated: signature, expiry, issuer, audience; algorithm pinned.
- Rate limit on login, reset and OTP endpoints, backed by a shared store when more than one instance serves traffic.
- Reset tokens time-limited (≤ 1 hour) and single-use; no user enumeration in login or reset responses.
- MFA where the SPEC requires it.

**A08 Software or Data Integrity Failures**
- No deserialization of untrusted data into objects (pickle, Java serialization, YAML full load).
- Webhook payloads verified by signature; OAuth with PKCE and `state`.
- Third-party scripts with integrity hashes; updates and artifacts verified.
- CI/CD: workflows do not run untrusted code with secrets in scope.

**A09 Security Logging and Alerting Failures**
- Security events logged: login success and failure, permission denials, admin actions, money movement.
- No secrets, tokens or full card numbers in logs; personal data in logs minimized.
- An alert exists for the events the SPEC calls sensitive (§25), or the gap is a finding.

**A10 Mishandling of Exceptional Conditions**
- Fails closed: an error in an auth, permission or validation path denies.
- Error bodies generic to the user; stack traces, SQL and internals go to server logs only.
- Every error path handled; no security control disabled or caught-and-ignored as a "fix".
- Resource limits on input size, time and recursion.

## 3. OWASP Top 10 for LLM Applications (2025)

Only when the scope calls an LLM (chat, summarizer, agent, RAG). Otherwise one line: `N/A: no LLM in scope`.

| ID | Check |
|---|---|
| LLM01 Prompt Injection | Untrusted text reaching the context (user message, fetched page, document) cannot widen permissions: they are enforced in code, not in the prompt. |
| LLM02 Sensitive Information Disclosure | No secrets, other users' or tenants' data, or unneeded personal data in the context; outputs filtered where they could echo it. |
| LLM03 Supply Chain | Models, datasets, plugins vetted like dependencies; pinned versions. |
| LLM04 Data and Model Poisoning | Fine-tuning and RAG sources trusted and validated before use. |
| LLM05 Improper Output Handling | Model output never into `eval`, SQL, shell, HTML or a path; parsed, schema-validated, then encoded. |
| LLM06 Excessive Agency | Tool permissions scoped; every tool argument validated; destructive actions confirmed. |
| LLM07 System Prompt Leakage | Nothing in the system prompt that must stay secret. |
| LLM08 Vector and Embedding Weaknesses | Embeddings partitioned per tenant; documents validated before indexing. |
| LLM09 Misinformation | Critical answers grounded or checked; a human in the loop where the SPEC says. |
| LLM10 Unbounded Consumption | Token, rate and loop or recursion limits set. |

## 4. Privacy

Only when personal data is in scope (it is collected, stored, logged, or sent onward). Otherwise one line: `N/A: no personal data in scope`.

| Item | Pass means |
|---|---|
| **Classification** | Every new field is known as non-personal, personal (name, email, IP, device or user ID) or sensitive (health, finance, precise location, biometrics, government IDs, anything about minors), and handled to its class. |
| **Minimisation** | Each personal field has a stated purpose; none collected "for later"; none in telemetry or analytics without need. |
| **Retention** | Every store of personal data has a TTL or a deletion job, including caches, search indexes, analytics copies and backups. |
| **Deletion and export** | A user's data can be found and erased or exported end to end; "delete account" removes the data, not only a flag. |
| **Consent and DPA** | Collection and third-party sharing (analytics, ads, an LLM vendor) are consented and auditable; each vendor that receives personal data has a data-processing agreement (owner confirms if not in the repo); region is configuration, not hardcoded. |

A privacy gap is a finding with a severity like any other: the asset is the personal data, the impact is what a breach or a failed deletion request would expose.
