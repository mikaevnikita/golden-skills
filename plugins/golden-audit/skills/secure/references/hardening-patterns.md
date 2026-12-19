# Hardening patterns

One concrete implementation per control, for the `Fix:` line of a finding and for whoever builds the fix. Open the section the finding needs; this file is not read top to bottom. Examples are TypeScript/Express; the rule carries to any stack, the code is one way to meet it.

## Always / Ask first / Never

The default boundaries for code that touches a sensitive area. A project's own SPEC §24 Boundaries take precedence; a finding may cite either.

**Always**
- Validate external input at the boundary with a schema; use only the parsed value downstream.
- Parameterize every query and command; encode output through the framework.
- Check authorization on the resource, not only authentication.
- HTTPS for external calls; hash passwords with bcrypt, scrypt or argon2.
- Security headers on every response; session cookies `httpOnly`, `secure`, `sameSite`.
- Run the native dependency audit against the committed lockfile before a release.

**Ask first** (the owner approves)
- A new authentication flow or a change to auth logic.
- A new category of sensitive data stored (personal, payment).
- A new external integration, a CORS change, a file upload handler.
- A change to rate limits; a new elevated role or permission.

**Never**
- Commit secrets; log passwords, tokens or full card numbers.
- Trust client-side validation as a boundary.
- Disable a security header or control for convenience, or as a fix.
- Pass user data or model output to `eval`, `innerHTML`, a shell or a raw query.
- Keep auth tokens in client-accessible storage (`localStorage`).
- Return stack traces or internal errors to users.

## Injection

```typescript
// BAD
const q = `SELECT * FROM users WHERE id = '${userId}'`;
// GOOD
const user = await db.query('SELECT * FROM users WHERE id = $1', [userId]);
const user2 = await prisma.user.findUnique({ where: { id: userId } });
```

## Authentication and sessions

```typescript
import { hash, compare } from 'bcrypt';
const hashed = await hash(plaintext, 12);
const ok = await compare(plaintext, hashed);

const SESSION_SECRET = process.env.SESSION_SECRET;
if (!SESSION_SECRET) throw new Error('SESSION_SECRET not configured');
app.use(session({
  secret: SESSION_SECRET, resave: false, saveUninitialized: false,
  cookie: { httpOnly: true, secure: true, sameSite: 'lax', maxAge: 24 * 60 * 60 * 1000 },
}));
```

`sameSite: 'none'` sends the cookie on cross-site requests: it gives up the CSRF defence.

## Cross-site scripting

```typescript
element.innerHTML = userInput;            // BAD
return <div>{userInput}</div>;            // GOOD: framework escaping
const clean = DOMPurify.sanitize(html);   // only when raw HTML is unavoidable
```

## Access control

```typescript
app.patch('/api/tasks/:id', authenticate, async (req, res) => {
  const task = await tasks.findById(req.params.id);
  if (!task) return res.status(404).json({ error: { code: 'NOT_FOUND' } });
  if (task.ownerId !== req.user.id) return res.status(403).json({ error: { code: 'FORBIDDEN' } });
  return res.json(await tasks.update(task.id, req.body));
});
```

## Misconfiguration: headers and CORS

```typescript
app.use(helmet());
app.use(helmet.contentSecurityPolicy({ directives: {
  defaultSrc: ["'self'"], scriptSrc: ["'self'"], imgSrc: ["'self'", 'data:'], connectSrc: ["'self'"],
}}));
app.use(cors({ origin: process.env.ALLOWED_ORIGINS!.split(','), credentials: true }));
```

Headers to expect: `Content-Security-Policy`, `Strict-Transport-Security: max-age=31536000; includeSubDomains`, `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy` for unused features.

## Sensitive data exposure and errors

```typescript
function toPublic(user: UserRecord): PublicUser {
  const { passwordHash, resetToken, ...pub } = user;
  return pub;
}
// error body: generic to the user, details to the server log only
res.status(500).json({ error: { code: 'INTERNAL_ERROR', message: 'Something went wrong' } });
```

## Schema validation at boundaries

```typescript
const CreateTask = z.object({
  title: z.string().trim().min(1).max(200),
  priority: z.enum(['low', 'medium', 'high']).default('medium'),
});
const r = CreateTask.safeParse(req.body);
if (!r.success) return res.status(422).json({ error: { code: 'VALIDATION_ERROR', details: r.error.flatten() } });
await tasks.create(r.data); // only the parsed value from here on
```

## File upload

```typescript
const ALLOWED = ['image/jpeg', 'image/png', 'image/webp'];
if (!ALLOWED.includes(file.mimetype)) throw new ValidationError('type');
if (file.size > 5 * 1024 * 1024) throw new ValidationError('size');
// the extension proves nothing; check magic bytes when the content matters
```

## Server-side request forgery

```typescript
const ALLOWED_HOSTS = new Set(['hooks.example.com']);
async function prevalidate(raw: string): Promise<URL> {
  const url = new URL(raw);
  if (url.protocol !== 'https:' || !ALLOWED_HOSTS.has(url.hostname)) throw new Error('not allowed');
  const addrs = await lookup(url.hostname, { all: true });
  if (addrs.some((a) => ipaddr.parse(a.address).range() !== 'unicast')) throw new Error('private address');
  return url;
}
await fetch(await prevalidate(req.body.url), { redirect: 'error' });
```

This is pre-validation only: `fetch` resolves DNS again, so a short-TTL record can rebind to an internal address between check and connect. For untrusted URLs, use a transport that connects only to the validated address (keeping the original host for `Host`, SNI and certificate checks), or an egress proxy that enforces the policy at connect time.

## Destructive operations on derived paths

```typescript
const ROOTS = ['/var/lib/myapp/sessions'];
async function resolveDeletable(candidate: string, expectedOwner: string) {
  const target = await realpath(resolve(candidate));           // symlinks resolved first
  const inRoot = ROOTS.some((root) => {
    const rel = relative(root, target);
    return rel !== '' && rel !== '..' && !rel.startsWith(`..${sep}`) && !isAbsolute(rel);
  });
  if (!inRoot) throw new Error(`refusing: outside allowed roots (${target})`);
  const owner = await readFile(join(target, '.owner'), 'utf8').catch(() => null);
  if (owner?.trim() !== expectedOwner) throw new Error(`refusing: unproven owner (${target})`);
  return target;
}
```

Limits: a marker inside the tree is self-attestation (the expected owner must come from authenticated state, the marker needs integrity protection); returning a path leaves a check/use race where an untrusted process can swap an ancestor (hold a descriptor, no-follow operations). On refusal, stop; never fall back to a broader path.

## Rate limiting

```typescript
const authLimiter = new Ratelimit({ redis: Redis.fromEnv(), limiter: Ratelimit.slidingWindow(10, '15 m') });
const { success } = await authLimiter.limit(`login:${req.ip}`);
if (!success) return res.status(429).end();
```

An in-memory limiter behind several instances allows `max × instances`; on serverless it may never fire. Use a shared store.

## Secrets

`.env.example` committed with placeholders; `.env`, `.env.local`, `.env.*.local`, `*.pem`, `*.key` in `.gitignore`. A secret that reached a remote is compromised: revoke and reissue it first, then purge history. Staged-diff check that prints file names, never values: `git diff --cached -i -G'password|secret|api_key|token' --name-only`.

## LLM output handling

```typescript
const sql = await llm.generate(`SQL for: ${q}`); await db.query(sql);   // BAD
let intent;
try { intent = CommandSchema.parse(JSON.parse(await llm.replyJson(msg))); }
catch { throw new ValidationError('unexpected model output'); }
await runAllowlistedAction(intent.action, intent.params);              // GOOD
container.textContent = await llm.reply(msg);
```

## Data classification

| Class | Examples | Handling |
|---|---|---|
| Non-personal | aggregates, anonymized counts | normal |
| Personal | name, email, IP, device or user IDs | minimize, access-control, in export and delete |
| Sensitive | health, finance, precise location, biometrics, government IDs, minors | a stronger basis to collect, stricter access, often encryption and audit logging |
