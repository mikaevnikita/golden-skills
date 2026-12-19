# `observability`

> Package: `golden-audit`  ·  Invocation: discipline (agent loads it)

A rulebook for telemetry that stays in the code: logs, metrics, traces, alert rules and dashboards kept as code. It is not a process. Whoever runs the work (the /build coder, /fix, a small change in any path) decides what gets built; this skill decides how its telemetry is written. The agent loads it by description when it adds or changes telemetry, including the monitoring and alerts approved in /blueprint's needs check (SPEC §25). The project's own logger, metrics library, naming and alert format come first; the rules fill the gaps.

## When to use

- Adding or changing log lines, metrics, tracing or spans.
- Writing alert rules or dashboards-as-code.
- Implementing the metrics and alerts SPEC §25 approved.

**Not for:** temporary `[DEBUG-…]` probes during debugging (they follow /diagnose's rules and are removed); deploying or configuring monitoring infrastructure (collectors, backends, alert routing, hosted dashboards), which is the owner's work outside the repo.

## How it works

1. **Questions first.** Write down the 2–4 questions someone on call will ask (from SPEC §25 and §23 when present). Each gets one signal: a log (what happened here), a metric (how often, how fast), a trace (where the time went). A signal that answers no question is not added.
2. **Inventory.** Reuse the project's logger, metrics client, tracing, event names, labels and alert locations. A new telemetry library is the owner's decision (SPEC §16).
3. **Write by the rules.** Structured events with stable names; a correlation ID propagated on every outbound call and queue message; the entry point (scheduler, endpoint, CLI) stamped next to it when several write to one log; fields logged from an allowlist, never whole bodies or headers; no secrets or full personal data in logs, span attributes or labels; metric labels from small fixed sets.
4. **Alerts.** Each alert has a runbook of at least three lines (what it means, what to check first, who to escalate to), a threshold and duration from the SLO or history, and one of two severities: page or ticket. An alert whose answer is "ignore it" is not written.
5. **Prove it appears.** Run the path with the project's own tools and read the real output: the log line by its correlation ID, the metric series with its labels, linked spans, the alert rule check passing. Nothing is installed; a signal that cannot be seen locally is reported as `Not verified: <signal> — <why>`.

## Inputs and outputs

| Reads | Writes |
|---|---|
| SPEC §25, §23, §16 if present; the project's telemetry setup and alert rules | Telemetry code, alert rules and runbooks in the repo; a `Not verified:` line when a signal cannot be checked |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | — | — |
| Addy Osmani | `observability-and-instrumentation` | Define "working" first and pick a signal per question; structured logs with correlation ID and entry point; no secrets or personal data, allowlisted fields; label cardinality; tracing across boundaries; actionable alerts with a runbook and two severities; verify the telemetry itself |

**Changed or left out:**
- Textbook basics of logs, cardinality and tracing moved to `references/`; the body keeps only the deltas.
- RED/USE methods and the shared observability checklist were not taken.
- Monitoring infrastructure, deploy strategies and environments are out: the agent does not deploy.
- A threshold without a source is proposed to the owner, not invented.

## See also

- /blueprint — approves monitoring and alerts in SPEC §25.
- /build, /fix — the work that loads this discipline.
- /diagnose — owns temporary debug probes.
