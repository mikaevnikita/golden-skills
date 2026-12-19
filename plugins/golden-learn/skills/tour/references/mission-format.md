# MISSION.md format

`.scratch/tour/MISSION.md` holds the reason the owner is touring this project. Every lesson, exercise and source traces back to it.

## Template

```md
# Mission: <project name>

## Why
<1-3 sentences. The concrete work the owner must be able to do here, and by when. "Ship features in billing within two weeks", not "understand the codebase".>

## Success looks like
1. <An observable thing the owner can do in this repo: "add an endpoint to billing with its test and run `check` green">
2. <…>

## Constraints
- <Time per session, deadline, how they like to learn, what they cannot run locally>

## Out of scope
- <Modules, services or layers the tour will not cover, so lessons stay on the mission>
```

## Rules

- **One mission per project.** A second goal either fits this mission or waits until this tour ends.
- **Concrete over abstract.** Each "Success looks like" item is checkable by an exercise in this repo; number them, records cite them by number.
- **Push back on vagueness.** If the owner cannot say what work they will do here, interview before writing anything. A vague mission yields abstract lessons and no way to finish.
- **Changing the mission** needs the owner's yes; then update this file and write a learning record on what shifted and why.
- **Short.** Past one screen it has become a plan; cut it back.
