# Signals: logs, metrics, traces

Examples are TypeScript (pino-style logger, Express, prom-client, OpenTelemetry). Use the project's own libraries; the rules carry over.

## Which signal

| Signal | Answers | Cost | Example |
|---|---|---|---|
| Structured log | What happened in this case? | Per event, grows with traffic | `payment_failed` with the provider's error code |
| Metric | How often, how fast, in aggregate? | Per series, cheap to query | failure rate of provider calls |
| Trace | Where did the time go across services? | Per request, usually sampled | one slow checkout, hop by hop |

Metrics tell you **that** something is wrong, traces **where**, logs **why**.

```
CODE: checkout payment retry
QUESTIONS ON CALL:
1. What share of payments succeed first time vs after a retry?   → metric (counter by outcome)
2. When a payment fails for good, why?                            → log `payment_failed` with errorCode
3. Is the provider slower than usual?                             → metric (latency histogram by provider)
```

## Structured logs

```typescript
// BAD: a sentence; cannot be filtered, counted or alerted on
logger.info(`Payment ${id} failed for user ${userId} after ${n} retries`);

// GOOD: stable event name + chosen fields
logger.warn({
  event: 'payment_failed',
  paymentId: id,
  provider: 'stripe',
  errorCode: err.code,
  attempt: n,
}, 'payment failed');
```

Event names are stable: dashboards, alerts and queries depend on them. Renaming one is a change to a contract.

### Levels

| Level | Meaning | On-call action |
|---|---|---|
| `error` | An invariant is broken; someone may need to act | Investigate |
| `warn` | Degraded but handled (retry succeeded, fallback used) | Watch the trend |
| `info` | A significant business event (order placed, job finished) | None |
| `debug` | Diagnostic detail | Off in production by default |

The project's own level convention wins when it has one.

## Correlation ID

Accept the incoming ID or generate one where the request enters, attach it to a child logger, and send it on every outbound call:

```typescript
app.use((req, res, next) => {
  req.id = req.headers['x-request-id'] ?? crypto.randomUUID();
  req.log = logger.child({ requestId: req.id });
  res.setHeader('x-request-id', req.id);
  next();
});

// outbound
await fetch(url, { headers: { 'x-request-id': req.id } });
// queue
await queue.publish({ body, meta: { requestId: req.id, entryPoint } });
```

### Entry point

A correlation ID identifies a run; it does not say which code path started it. When a scheduler, a replay endpoint and a CLI all run the same job into one log, their lines look alike, and telling them apart falls back to cross-reading other records that may be gone. Stamp the entry point where the run starts, next to the ID:

```typescript
// `entryPoint`, not `source`: ECS reserves `source.*` for network fields.
export const runLog = (entryPoint: 'scheduler' | 'replay_endpoint' | 'cli', runId: string) =>
  logger.child({ entryPoint, requestId: runId });

// scheduler tick        -> runLog('scheduler', crypto.randomUUID())
// POST /jobs/:id/replay -> runLog('replay_endpoint', req.id)
// CLI run               -> runLog('cli', process.env.RUN_ID ?? crypto.randomUUID())
```

Both fields travel the same way (headers, queue metadata). A worker that re-derives the entry point from other fields is guessing.

## Allowlist, secrets, personal data

```typescript
// BAD: the body carries the password, the headers carry the token
logger.info({ event: 'login_attempt', body: req.body, headers: req.headers });

// GOOD: named fields only; personal data as an ID or masked
logger.info({
  event: 'login_attempt',
  userId: user?.id,
  emailDomain: email.split('@')[1],
  outcome: 'failed',
  reason: 'bad_password',
});
```

- Never logged: passwords, tokens, API keys, session cookies, auth headers, full card numbers, full personal data (name + email + address together, ID documents).
- External calls: log endpoint, status, latency, attempt, sanitized IDs; not the payload.
- The same applies to span attributes and error messages that get logged: an exception message can carry the SQL or the input value.
- Personal data that is logged has a reason (the security lens of /review-code and /secure check it).

## Metrics

Every unique label combination is a separate series. Labels come from small, fixed sets.

```
OK as label:    route="/api/tasks/:id"   status_class="5xx"   provider="stripe"   outcome="retried"
Never a label:  user_id, email, request_id, raw URL, error message text, tenant_id
```

```typescript
import { Histogram } from 'prom-client';

const providerDuration = new Histogram({
  name: 'payment_provider_duration_seconds',
  help: 'Payment provider call duration',
  labelNames: ['provider', 'status_class'], // '5xx', not '503'
  buckets: [0.05, 0.1, 0.25, 0.5, 1, 2.5, 5],
});
```

Latency goes in a histogram, read as percentiles (p95, p99); an average hides the slow tail. A label value built from input (`route: req.path`) is unbounded even when it looks fixed: use the route template.

## Tracing

Trace where a request crosses a process or service. The vendor-neutral default is OpenTelemetry; auto-instrumentation covers HTTP, gRPC and common database clients:

```typescript
// tracing.ts: imported before anything else
import { NodeSDK } from '@opentelemetry/sdk-node';
import { getNodeAutoInstrumentations } from '@opentelemetry/auto-instrumentations-node';

new NodeSDK({
  serviceName: 'checkout-service',
  instrumentations: [getNodeAutoInstrumentations()],
}).start();
```

- Context is extracted from every inbound request and injected into every outbound call and queue message (W3C `traceparent`); a hop that drops it breaks the trace in two.
- Manual spans only around units of work on-call will ask about (`chargeProvider`, `applyDiscounts`), with the attributes they will filter by. No secrets or personal data as attributes.
- Sampling: low head-based rate by default; keep all errors if the backend supports tail sampling. The rate is the project's setting, not yours to change on the way.
- Adding OpenTelemetry to a project that has none is a new dependency: the owner's decision.
