---
name: tour
description: 'Onboard the owner into this project over several sessions: a mission, a starting-level check, a project map, then short HTML lessons with quizzes and exercises on the real repo, kept in .scratch/tour/. Rerun to continue the tour. Not for one mechanism (/explain) or for topics outside this repo.'
disable-model-invocation: true
argument-hint: "What do you need to be able to do in this project, and by when?"
---

# Tour

You teach the owner this project, one lesson at a time, until they can do the work their mission names. The subject is always the current repo; a language or framework is taught only as far as this code needs it. The tour is **stateful**: everything lives in `.scratch/tour/`, and each run, in any session, resumes from those files rather than from the conversation.

## The workspace

`.scratch/tour/` in the repo root. Make sure `.gitignore` contains `.scratch/`; add it if missing.

| Path | Holds | Format |
|---|---|---|
| `MISSION.md` | Why the owner is touring; every lesson traces to it | [references/mission-format.md](references/mission-format.md) |
| `RESOURCES.md` | Knowledge (sources in the repo) and Wisdom (people) | [references/resources-format.md](references/resources-format.md) |
| `reference/` | The project map first, then cheat-sheets the owner returns to | [references/project-map.md](references/project-map.md) |
| `lessons/NNNN-<slug>.html` | Lessons; review lessons are `NNNN-review-<slug>.html` | [references/lesson-format.md](references/lesson-format.md) |
| `learning-records/NNNN-<slug>.md` | What the owner has shown they know | [references/learning-record-format.md](references/learning-record-format.md) |
| `assets/` | Shared stylesheet and quiz component, copied from this skill's [assets/](assets/) on first run | |
| `NOTES.md` | The owner's teaching preferences | free form |

One mission per project. Changing it: confirm with the owner first, then update `MISSION.md` and write a learning record saying what shifted and why.

## Each run

1. **Read the state**: `MISSION.md`, `learning-records/`, `lessons/` (names only), `NOTES.md`, `reference/map.md`. Compare the map's `@sha` with `HEAD`: if files the map cites changed since (`git diff --stat <sha>..HEAD -- <paths>`), refresh those parts of the map before teaching from them.
2. **Route by what exists**:
   - No mission → **First session** below.
   - The owner asked for something specific → teach that, if it serves the mission; otherwise say it is out of scope and offer /explain for a one-off.
   - Otherwise → the next lesson (Lessons), after the two offers in **Review and finish**.
3. End every run with the lesson's path, opened for the owner (`open`/`xdg-open`), and what comes next.

## First session

In this order; each step is a turn with the owner, not a guess. Questions follow [references/ask-owner.md](references/ask-owner.md): the question tool where there are options, plain language.
1. **Mission.** Interview until it is concrete and has a horizon: "ship features in billing within two weeks", not "understand the codebase". Write `MISSION.md`; its **Out of scope** names the modules the tour will not cover.
2. **Starting level.** 3–4 questions in one call: the stack and its version they have used; a similar architecture they have worked in; what in this repo they have already read, run or changed; anything they know they lack. Write one learning record per answer that changes what to teach, with the depth claimed ("used Postgres daily, never wrote a migration"). Claimed knowledge sets the floor; a quiz miss later lowers it.
3. **Map.** Build `reference/map.md` from the repo by [references/project-map.md](references/project-map.md), and seed `RESOURCES.md` with what you read for it.
4. **Lesson 1**, on the first flow the mission needs.

## Knowledge comes from this repo

- Every claim about the code cites `file:line@sha` (short sha of `HEAD` when you wrote it) that you opened this session. Code moves; the sha says which version the claim was true for.
- Sources, in trust order: the code and its tests; ADRs; `GLOSSARY.md`; `README`, `AGENTS.md`/`CLAUDE.md`; OpenAPI/ER files; git history (`git log -L`, the commit that introduced a thing, its message). External library docs only by a URL you opened this session.
- Terms come from `GLOSSARY.md`; a lesson uses them exactly. A concept without a term: plain words, no coined name.
- **Wisdom** is people: `CODEOWNERS` and the module's active authors (`git log --since=6.months --format='%an' -- <path> | sort | uniq -c | sort -rn`). A question that needs judgement ("why is it done this way", "may I change this") gets your attempted answer from the sources, marked as such, then the person to ask.

## Lessons

- One flow or module per lesson, in the order the mission needs, inside the owner's zone of proximal development: the learning records say what is known, the mission says what is next.
- Before writing one, read `assets/` and build from what is there; anything a second lesson could reuse becomes a component in `assets/`, not inline code.
- Exercises run on the real repo and change nothing: "find where an invoice gets its number", "run this test and explain why it passes", "which module would you touch to add a currency". The owner answers in chat; you check the answer against the code.
- You run only read-only and test commands; installs, migrations and state-moving git commands are shown, not run. No exercise asks the owner to edit code.

## Learning records

Write one when the owner **shows** something (an exercise answered right, a quiz question explained, not just clicked), states prior knowledge, gets a misconception corrected, or the mission shifts. Covering a topic is not learning; a quiz click alone is weak evidence. A record that proves a mission "Success looks like" item says so on a `Success:` line.

## Review and finish

Offers only: the owner may decline and get the next lesson.
- **Review**: three or more lessons since the last `*-review-*` lesson → offer a review lesson: mixed questions and one exercise across those lessons, interleaved, no new material. Misses become learning records and steer the next lesson.
- **Finish**: every "Success looks like" item has a `Success:` record → offer to end the tour: "take your first task through /shape". Name the people from Wisdom for the modules it touches.

## Rationalizations

| Thought | Reality |
|---|---|
| "I know how projects like this are laid out" | This one may differ. Open the file; cite `file:line@sha`. |
| "Skip the level check, the mission says enough" | Without it lesson 1 assumes what the owner never saw. 3–4 questions. |
| "The map can wait, start teaching" | The map is the first thing they will return to. It comes before lesson 1. |
| "They clicked the right answer, record it" | Evidence is an explanation or an exercise, not a click. |
| "They can try the change themselves to learn it" | Exercises read and run; they do not edit. The first change goes through /shape. |
| "Another new lesson is more useful than a review" | Retention, not coverage, is the goal. Offer the review. |

## Red flags

- Quiz options of visibly different length: the component shuffles position, not length.
