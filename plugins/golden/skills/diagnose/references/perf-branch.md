# Performance bugs

"X got slow", "this endpoint times out since the release". Logs rarely find these; measurement does. The order is **baseline → bisect → guard**, and the guard command is this bug's red test. Measure first; a fix comes only in /fix.

## 1. Baseline

Name the metric the user feels (p95 latency of one endpoint, wall time of one command, LCP of one page, query time) and one command that measures it. Then measure it at two refs: the bad one (HEAD) and a good one (the last release, the tag the owner says was fine), each in its own worktree, never by switching the owner's checkout.

Honest numbers, or none:
- **Same conditions** on both sides: one machine and sitting, nothing else running (no builds, tests or agents), same data at the same size, production build mode, same flags and environment, same concurrency. Write the conditions next to every output.
- **Warm-up**: one run discarded on each side. A cold-start metric says "cold" and clears the same caches before every run instead.
- **Runs**: 5 by default, after the warm-up; interleave good and bad runs (G B G B …), never all of one side first, so drift lands on both.
- **Median and min–max** per side. **Noise** = the larger min–max spread of the two. A difference within noise is not a regression. A spread wider than about 20% of the median means the conditions are unequal: find why and remeasure.
- A number exists only with its command and its raw output file under `.scratch/<bug>/perf/`. Anything else is `not measured`.
- **Lab and field stay apart.** Lab is one machine under fixed conditions; field is real users over time. Field data (RUM, CrUX, production metrics) comes only from the owner, labelled with its source and window, and never fills a lab gap or enters a lab median.
- Local or a test environment only. Staging only on the owner's words; production never, not even a light read-only load.

"Unbounded" or N+1 shows as growth, not one timing: the same operation at N and 10N, both medians, and the query count where it can be counted.

## 2. Bisect

The good ref is green and the bad one red under the threshold below: `git bisect run` the guard between them (loop.md, "Regressions"). Each bisect step measures with the same command and runs; a step whose median lands within noise of the threshold is ambiguous, so the guard exits `125` (skip) there rather than guessing. The culprit commit's diff feeds the hypotheses; a profile or a query plan at the culprit and its parent is usually the decisive probe.

No good ref (the path was always slow, or the slowdown is in data, not code): skip bisect, profile the bad ref, and say in DEBUG.md why there was no bisect.

## 3. Guard command

A command that goes **red when the metric exceeds a threshold**: it runs the measurement with the fixed runs, takes the median, exits `1` above the threshold and `0` at or below it. The threshold sits between the good and the bad median, beyond noise from both (for example, the good median plus twice the noise). Record in DEBUG.md: metric, command, runs, data size, good and bad medians with min–max, noise, threshold.

Where a deterministic proxy exists, it is the better guard: a query count for N+1, a row-limit assertion for an unbounded read, the bundle size check for a heavy import. Timing in a unit test is flaky; a timing-only guard stays a loop command, not a test in the suite, and DEBUG.md says so.

## What /fix does with it

Keep/revert with the same guard: one change per attempt, the same command, data, build mode, machine and runs; keep only if the median moves below the threshold by more than the noise and every test stays green; within noise or worse → revert. Write the guard so it can be run that way.
