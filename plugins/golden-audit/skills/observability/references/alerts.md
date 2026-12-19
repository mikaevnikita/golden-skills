# Alerts and runbooks

An alert rule in the repo (Prometheus rules, a Terraform or YAML alert, dashboards-as-code) is yours to write. Routing it to a person, the on-call rotation and the hosted alerting service are outside the repo: the owner confirms them.

## Actionable

An alert is actionable when someone receiving it knows what to do. Alert on what users feel; causes go on a dashboard:

```
SYMPTOM (alert):                 CAUSE (dashboard, not an alert):
error rate > 1% for 5 min        CPU at 85%
p99 latency > 2 s for 10 min     one pod restarted
queue age > 10 min               disk at 70%
```

A cause-based alert fires when nothing is wrong and stays silent on the failure nobody predicted. If the honest response is "ignore it, it heals itself", the alert is not written.

## Every alert has

1. **A runbook**, at least three lines (below), linked from the rule.
2. **A threshold and a duration with a source**: the SLO or NFR in SPEC §23, or historical data you can point at. No source → propose a value with its reason and let the owner confirm it; do not invent one quietly.
3. **One of two severities**:
   - **page**: users are hurt now, act now;
   - **ticket**: degraded, act this week.
   A third tier becomes noise that teaches people to ignore all of them.

```yaml
# example: Prometheus rule
- alert: CheckoutPaymentFailureRateHigh
  expr: |
    sum(rate(payment_attempts_total{outcome="failed"}[5m]))
      / sum(rate(payment_attempts_total[5m])) > 0.02
  for: 10m                       # SLO: 99% success; 2% for 10 min burns the monthly budget in a day
  labels:
    severity: page
  annotations:
    runbook: docs/runbooks/checkout-payment-failure-rate-high.md
```

## Runbook

Three questions, answered without the reader having to think: what is happening, what to check first, who to call if that does not resolve it. Put it where the project keeps runbooks; none → `docs/runbooks/<alert-name>.md`, or the rule's annotation if the project keeps them there.

```markdown
# Runbook: CheckoutPaymentFailureRateHigh
**Means:** payments are failing above the SLO; usually the provider is degraded or a deploy broke the request.
**First check:** `payment_failed` events in the last 15 min grouped by `errorCode`; provider status page; last deploy time.
**Escalate to:** payments on-call; if the provider is down, the provider's support line.
```

Add steps only when the first check is not enough to decide. A runbook that names the three common causes beats a long one nobody reads.

## SPEC §25

When the SPEC has §25 Alerts, its condition, threshold, recipient and runbook line are the approved design: implement them as written. A severity missing there is page or ticket by the rule above; a threshold with no source, or a change to an approved one, goes to the owner.
