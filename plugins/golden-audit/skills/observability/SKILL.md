---
name: observability
description: Rules for telemetry in code. Use when adding or changing logs, metrics, tracing, alerts or dashboards-as-code, including the monitoring and alerts approved in /blueprint's needs check (SPEC §25). Covers which signal answers which question, structured logs with a correlation ID, secrets and personal data, metric label cardinality, actionable alerts with a runbook, and proving the telemetry appears. Not for temporary /diagnose probes or deploying monitoring infrastructure.
---

# Observability

This is a rulebook, not a process. Whatever runs the work (the /build coder, /fix, a small change) decides what gets built; these rules decide how its telemetry is written. The project wins: its logger, metrics library, tracing setup, naming and alert format come first, and the rules here fill the gaps. A brief more specific than this one wins for its own run.

Details and examples: [references/signals.md](references/signals.md) (logs, levels, correlation ID and entry point, allowlist, metric labels, tracing), [references/alerts.md](references/alerts.md) (actionable alerts, severity, runbook). Examples are TypeScript; the rules are not.

## Before the first line

- **Questions first.** Write down the 2–4 questions someone on call will ask about this code ("how many payments fail after the retry, and why?"). SPEC §25 names the metrics and alerts when there is one; the questions come from §25 and §23. Each question gets one signal: a **log** says what happened in this case, a **metric** says how often or how fast in aggregate, a **trace** says where the time went across services. A signal that answers no question is not added.
- **Inventory.** Find the project's logger, metrics client, tracing setup, existing event names and label sets, and where alert rules and runbooks live. Reuse them. A new telemetry library is a new dependency, which is a decision for the owner (SPEC §16), not something to add on the way.
- **Scope.** Telemetry in the repo is yours: emitting code, alert rules and dashboards kept as code. Deploying or configuring monitoring infrastructure (collectors, backends, alert routing to people, hosted dashboards) is not: name it to the owner as outside the repo.

## Rules

- Standard telemetry practice applies (structured events with a stable name, consistent levels, a correlation ID propagated with trace context on every outbound call and queue message, metric labels from small fixed sets); examples in [references/signals.md](references/signals.md).
- **Entry point next to the correlation ID.** When more than one entry point (scheduler, endpoint, CLI) writes to one log, stamp the entry point where the run starts and propagate it like the correlation ID.
- **Allowlist fields.** Log the fields you chose by name. Never a whole request or response body, headers, or an object dumped as is. Secrets, tokens, passwords and full personal data stay out of logs, span attributes and metric labels: log an ID or a masked form instead.
- **Alerts are actionable**: each has a runbook of at least three lines (what it means, what to check first, who to escalate to), a threshold and a duration taken from the SLO or from history, never a guess, and one of two severities, **page** (users hurt now) or **ticket** (degraded, this week). An alert whose answer is "ignore it" is not written.

Temporary `[DEBUG-…]` probes from /diagnose are not telemetry: they follow diagnose's rules and leave before its gate. This rulebook is for what stays in the code.

## Prove it appears

Telemetry is code and can be wrong. Before calling it done, run the path with the project's own tools (its tests, the app started locally, its CLI) and read the actual output:

- **Log**: trigger the path, including one failure; find the line by its correlation ID; fields are structured (no `[object Object]`), no secret or personal value appears.
- **Metric**: hit the path; the series shows up (the local metrics endpoint, the test registry) with the expected labels and a sane value.
- **Trace**: one request shows its spans linked under one trace ID, in whatever the project prints or exports locally.
- **Alert rule**: the project's own rule check or test passes, and the runbook it points to exists.

A test that asserts the event is emitted counts. Install nothing to verify; when the project has no way to see a signal locally, say so in one line: `Not verified: <signal> — <why>`.

## Rationalizations

| Thought | Reality |
|---|---|
| "I'll add logging after it works" | After means after the first incident, the most expensive moment to find out you are blind. |
| "Logging the whole request is easier to debug" | It is also how tokens and personal data leak. Allowlist the fields. |
| "User ID as a label makes debugging easier" | Every value is a new series; the metrics backend falls over. User IDs belong in logs. |
| "Alert on everything, tune later" | A noisy pager trains people to ignore it. The tuning never happens; the missed real page does. |
| "The threshold looks reasonable" | Reasonable is a guess. Take it from the SLO or from history, or ask the owner. |
| "The code calls the logger, so it logs" | Wrong level, filtered sink, lost context: read the real output. |
