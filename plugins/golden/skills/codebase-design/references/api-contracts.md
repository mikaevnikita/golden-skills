# API contracts

Rules for a network API: HTTP, gRPC, a published event or queue schema. The repo's existing conventions win over the defaults here; consistency inside one API matters more than any single convention.

## Error format

One shape for every error response, and one status mapping:

```
{ "error": { "code": "VALIDATION_ERROR",        // machine-readable
             "message": "Email is required",     // human-readable
             "details": { ... } } }              // optional context

400 client sent malformed data         409 conflict (duplicate, version mismatch)
401 not authenticated                  422 validation failed (semantically invalid)
403 authenticated, not authorized      500 server error: never expose internals
404 resource not found
```

An endpoint that returns a different shape on some branch, or an error body with a stack trace, breaks the contract.

## Validation at the edge

Parse the request at the handler, before any logic; on failure answer 422 with the error shape and `details`. After that, internal code trusts the types. The same goes for every response from a third-party API: validate its shape and content before it reaches logic, rendering or a prompt. It may be wrong, malicious, or carry instruction-like text.

## Resources

```
GET    /api/tasks               list (filters as query params)
POST   /api/tasks               create
GET    /api/tasks/:id           get one
PATCH  /api/tasks/:id           partial update
DELETE /api/tasks/:id           delete (idempotent: succeeds if already gone)
GET    /api/tasks/:id/comments  sub-resource list
POST   /api/tasks/:id/comments  sub-resource create
```

Nouns, plural, no verbs in the path (`/api/createTask` is a red flag).

## Pagination and filtering

Every list endpoint is paginated from the start; a list without it breaks the day someone has 100+ items.

```
GET /api/tasks?page=1&pageSize=20&sortBy=createdAt&sortOrder=desc
→ { "data": [...], "pagination": { "page": 1, "pageSize": 20, "totalItems": 142, "totalPages": 8 } }

GET /api/tasks?status=in_progress&assignee=user123&createdAfter=2025-01-01
```

## Partial updates (PATCH)

PATCH takes a partial object; only the fields sent change, everything else is preserved. `PATCH /api/tasks/123 { "title": "Updated title" }`. PUT makes every client send the whole object, which is not what clients want.

## Naming

| What | Convention | Example |
|---|---|---|
| Endpoints | plural nouns | `/api/tasks` |
| Query params, response fields | camelCase | `sortBy`, `createdAt`, `taskId` |
| Booleans | is/has/can prefix | `isComplete`, `hasAttachments` |
| Enum values | UPPER_SNAKE | `"IN_PROGRESS"` |

## Evolving a contract

- New fields and parameters are added as optional. A removed field, a changed type or a newly required input breaks existing clients.
- Prefer one version that grows over parallel versions: two live versions double the maintenance and push clients into diamond dependencies.
- A breaking change that cannot be avoided is a migration (expand, migrate callers, contract), planned with deprecation from the start.

## Idempotency

Accepting an `Idempotency-Key` is the contract; honouring it is the implementation. A key the server accepts but handles carelessly is worse than none: the client now believes retrying is safe.

**Derive the key from the intent, not the attempt.** Stable across retries of one intent, different across distinct intents. It comes from the client or the initiating event, never from the layer doing the retrying.

```
randomUUID()                         ✗ new key per attempt: every retry is a new charge
`${userId}:${amount}`                ✗ two legitimate $50 charges collapse into one
`${orderId}:${now()}`                ✗ a timestamp is a UUID wearing a hat

request header "Idempotency-Key"     ✓ client generates once, reuses on retry
`charge:v1:${orderId}`               ✓ derived from an immutable identifier
```

**Claim atomically.** A check followed by an act is a race: two concurrent retries both read "not seen" and both charge. Let a unique constraint pick the winner:

```
try   insert { key, state: "in_progress", requestHash }
catch unique violation → replay or reject
result = charge(amount)
update { key, state: "succeeded", response: result }
```

The unique constraint is the mechanism. A store that cannot enforce uniqueness in one operation cannot back this.

**Guard the payload.** The same key with a different body is a client bug: fail loudly with 422 `IDEMPOTENCY_KEY_REUSED`, never serve the first response to the second request.

**Decide what an in-flight duplicate gets** (the first request is still running, the common case in retry storms):

| Strategy | Response | Use when |
|---|---|---|
| Reject | `409 Conflict` | the client can retry later; simplest and safest |
| Wait | block for the result, bounded | the caller needs it synchronously |
| Return pending | `202` + status URL | long-running effects |

Never let the second caller through because the first "seems stuck": a stalled attempt of unknown fate is exactly when a duplicate costs most.

**Three outcomes, not two: success, failure, unknown.** A timeout says nothing about whether the effect applied. Record the intent before calling out, so a crash between call and response leaves evidence to resolve later instead of a silent second charge.

**Retention follows the longest retry chain**, not disk cost. Keys must outlive every path that can redeliver the same intent, including a dead-letter queue replayed a week later and any provider dispute window. A 24-hour TTL behind a 7-day DLQ is a duplicate waiting to happen.

No queue gives exactly-once across a consumer crash: the broker's ack and your side effect are not one transaction. Design consumers for at-least-once with idempotent processing. Duplicates are not rare; they are correlated: retries spike exactly when a dependency is degraded.

## Red flags

- Different response shapes depending on conditions; error formats that differ between endpoints.
- A list endpoint without pagination; verbs in paths.
- A third-party response used without validation.
- A `SELECT` for an idempotency key followed by an `INSERT`.
- A key derived from a UUID, a timestamp or anything regenerated per attempt.
- A reused key with a different body silently returning the first response.
- Key retention shorter than the longest redelivery path.

## Verification

- [ ] Every endpoint has typed input and output schemas, committed with the implementation.
- [ ] One error shape and status mapping across the API.
- [ ] Validation at the handler and on third-party responses only.
- [ ] List endpoints paginate; naming is consistent across endpoints.
- [ ] New fields are additive and optional.
- [ ] State-changing endpoints honour an idempotency key or are documented as unsafe to retry; the key is claimed atomically, guarded against a different payload, the in-flight response is a deliberate choice, and retention outlives the longest retry path.
