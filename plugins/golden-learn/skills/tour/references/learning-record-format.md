# Learning record format

Records live in `.scratch/tour/learning-records/`, numbered `0001-<slug>.md`, `0002-<slug>.md`: scan for the highest number and add one. They are the teaching equivalent of ADRs: decision-grade facts about what the owner knows, used to pick the next lesson and to decide when the tour is done.

## Template

```md
# <What was learned or established>

<1-3 sentences: what the owner now knows or already knew, at what depth, and why it changes what to teach next.>

Evidence: <how it was shown: exercise answer, explained quiz question, stated prior experience>
Success: <mission item number and text, only if this record proves it>
```

A record can be one paragraph plus `Evidence:`. `Success:` appears only when the evidence shows the owner can do that mission item in this repo; a stated claim or a quiz click alone does not prove an item.

## Optional

- `Status: superseded by 0012` at the top, when a later record corrects this one. Keep the old record; how understanding moved is signal.
- `Implications:` what this unlocks or rules out, when it is not obvious.

## When to write one

1. **Shown understanding** of something non-trivial: an exercise solved on the repo, a quiz answer explained in their own words.
2. **Stated prior knowledge**, with the depth claimed. The starting-level answers produce these.
3. **A corrected misconception**: high value, it predicts the next stumble. Quiz misses and review misses land here.
4. **The mission shifted**: link `MISSION.md` and say what changed and why.

Not a record: a topic merely covered, or a log of what happened in a session.
