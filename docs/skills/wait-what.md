# /wait-what

> Package: `golden-learn`  ·  Invocation: owner command

"Stop. That last message did not land: re-pitch it." A one-paragraph command for the moment the agent's last message lost you. It asks the agent to say the same thing again with a little context, in plain, controlled language and in the project's own terms. It sits outside the paths and works in any session.

## When to use

- The agent's last message assumes context you do not have.
- An answer is dense, full of jargon or new names.
- You are lost about where the agent has got to.
- After /explain, when the explanation did not land.

**Not for:** a deeper explanation of a mechanism (/explain); learning the project step by step (/tour); asking for a shorter answer only (just say so).

## How it works

1. **The owner types /wait-what.** No argument is needed; it always refers to the last message.
2. **The agent re-pitches.** The body tells it: "I don't understand where you've got to here." It must give a little bit of context, speak in ASD-STE100 Simplified Technical English, and use the ubiquitous language from `GLOSSARY.md`.
3. **Other languages.** In a session that is not in English, the agent applies the STE100 rules in that language: short sentences, one idea each, active voice, one word for one meaning.
4. **It ends** with the re-pitched message. Nothing is written to disk and no state changes.

The skill is deliberately one paragraph long. The name describes the listener ("I am lost"), not the output ("be shorter"), so the answer comes back both shorter and with the missing context.

## Inputs and outputs

| Reads | Writes |
|---|---|
| The last message in the conversation; `GLOSSARY.md` | A re-pitched message in chat; no files |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `wait-what` | Almost verbatim: the name, the one-paragraph body, STE100 and the ubiquitous language from `GLOSSARY.md` |
| Addy Osmani | — | — |

**Changed or left out:**
- STE100 rules apply in the session's own language when it is not English.
- `GLOSSARY-MAP.md` dropped: the set has one glossary per project, not several contexts.
- Kept as a separate skill, not merged into /explain: a model copies the length of the skill, so a longer body would make the answer longer.

## See also

- /explain — a grounded explanation of one mechanism.
- /tour — structured onboarding into the project.
