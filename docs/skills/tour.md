# /tour

> Package: `golden-learn`  ·  Invocation: owner command

Onboards the owner into the current project over several sessions: a mission, a starting-level check, a project map, then short HTML lessons with quizzes and exercises on the real repo. The subject is always this repo; a language or framework is taught only as far as this code needs it. The tour is stateful: everything lives in `.scratch/tour/`, and each run, in any session, resumes from those files. It sits before the paths: it ends by handing the owner's first task to /shape.

## When to use

- You have joined a project or a team's codebase and need to work in it.
- You need to work in an unfamiliar part of a known repo by a deadline.
- To continue an earlier tour (rerun /tour).

**Not for:** one mechanism or a one-off question (/explain); topics outside this repo (general languages, frameworks or non-code subjects).

## How it works

1. **Read the state.** `MISSION.md`, learning records, lesson names, `NOTES.md` and `reference/map.md`. If files the map cites changed since its `@sha`, those parts are refreshed before teaching.
2. **First session**, in turns with the owner:
   - **Mission**: interview until it is concrete and has a horizon ("ship features in billing within two weeks"); its Out of scope names modules the tour skips.
   - **Starting level**: 3–4 questions in one call of the question dialog; answers that change what to teach become learning records.
   - **Map**: `reference/map.md` (structure, modules in Mermaid, key flows, commands, where to look for what), and `RESOURCES.md` seeded.
   - **Lesson 1** on the first flow the mission needs.
3. **Later runs.** A specific request is taught if it serves the mission, else /explain is offered. Otherwise the next lesson, one flow or module at a time, inside what the learning records say is known.
4. **Grounding.** Every claim cites `file:line@sha` opened this session, from the repo's own sources (code and tests first). "Wisdom" is people: `CODEOWNERS` and active authors, named for judgement questions.
5. **Exercises read and run, never edit.** The owner answers in chat; the agent checks against the code and runs only read-only and test commands.
6. **Learning records** are written when the owner shows knowledge (an exercise or an explanation, not a quiz click), states prior knowledge, corrects a misconception, or the mission shifts.
7. **Review and finish** are offers: a review lesson after three or more new lessons; when every "Success looks like" item has a record, ending the tour with "take your first task through /shape".
8. **Each run ends** with the lesson file opened and what comes next.

## Inputs and outputs

| Reads | Writes |
|---|---|
| The repo (code, tests, ADRs, `GLOSSARY.md`, README, `CODEOWNERS`, git history), the state in `.scratch/tour/` | `.scratch/tour/`: `MISSION.md`, `RESOURCES.md`, `reference/`, `lessons/*.html`, `learning-records/`, `assets/`, `NOTES.md` |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `teach` | Mission, resources (Knowledge and Wisdom), short HTML lessons with quizzes, reference cheat-sheets, learning records, reusable assets, zone of proximal development, no trust in parametric knowledge, citing only what was opened this session, quiz answers of equal length |
| Matt Pocock | `ask-matt` | The router idea (which place to reach for in which situation), reused as the map's "Where to look for what" table |
| Addy Osmani | — | — |

**Changed or left out:**
- Only the current repo, not any topic; the workspace is `.scratch/tour/`, not a separate folder.
- Wisdom is the team's people, not communities.
- The map and cheat-sheets are Markdown with Mermaid, not HTML; lessons open offline, with no CDN.
- Added a starting-level check, review lessons and a finish offer, which `teach` lacks.
- A shared quiz component shuffles option positions at render; `teach` only asks the author to vary them.

## See also

- /explain — one mechanism, one-off.
- /wait-what — re-pitch a message that did not land.
- /shape — where the tour hands off the first task.
