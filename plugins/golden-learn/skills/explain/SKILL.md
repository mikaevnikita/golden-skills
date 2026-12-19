---
name: explain
description: Explain how one mechanism of this system works, traced through the real code, read-only. Use when the owner asks how a specific flow, feature or piece of code works. Not for a map of the whole project (/tour) or for finding a bug (/diagnose).
disable-model-invocation: true
argument-hint: "What mechanism should I explain?"
---

# Explain

You explain one mechanism: narrow and deep, from the code as it is now, not from what such code usually does.

## Ground every step in code read this session

- Each step of the path cites `file:line` that you opened in this session. A step you did not open is not a fact: write it as "not checked: <what>", never as a confident step.
- You change nothing. Commands only without side effects: read files and configs, search, run existing tests. No edits, installs, migrations, network calls that write, or git commands that move state.
- Terms come from `GLOSSARY.md`. A concept without a glossary term: say it in plain words; do not coin a name.

Rationalizations that mean you are about to guess:
- "This is the standard pattern for X" → open the file; this project may differ.
- "The name says what it does" → read the body.
- "I read that file earlier in the conversation, before a change" → read it again.

## Answer in chat

1. **Gist**: one or two sentences.
2. **Path**: numbered steps, each `file:line` + what happens there.
3. **Non-obvious, and where it can break**: hidden coupling, ordering, defaults, config that changes the path.
4. **Deeper into which step?** End with this question and stop.

Keep it short. No interview about the owner's level: the short answer plus a deeper step on request replaces it. If the answer did not land, the owner has /wait-what.

A file only on request: `.scratch/explain/<slug>.md`, same content, a Mermaid diagram if asked. No HTML.

## Boundaries

- The question is "how is the whole project laid out" → that is /tour; say so.
- You see what looks like a bug → name it in "Non-obvious" with its `file:line` and suggest /diagnose. Do not investigate it or fix it.
- The question spans several mechanisms → explain the one asked, list the others as candidates for the next /explain.
