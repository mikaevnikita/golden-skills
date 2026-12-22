# /wayfinder

> Package: `golden`  ·  Invocation: owner command

/wayfinder handles a large effort whose destination can be named but whose route cannot yet be seen. The agent charts a map of decision tickets and works through them with the owner, one decision per session, until nothing is left to decide. It is the first step of the large path and ends at the map gate. The result is usually an approved `docs/capability-map.md`: modules, constraints and build order. Each module then runs as an epic on the medium path, /shape → /blueprint → ….

## When to use

- The effort needs more than one session and the route is unclear.
- A product build bundles several independently testable capabilities, each with its own users, data or acceptance.
- Resuming a map: `/wayfinder .scratch/<effort>` works the next frontier ticket, or takes in answers the owner brought back from someone else.

**Not for:** a single feature or a clear route (/shape; no fog means no map); stack, architecture, API or schema choices (they go on the map's `For /blueprint` list); building anything, scaffolding included (converge, then follow the normal path).

## How it works

1. **Entry check.** The agent reads the project docs and code, then checks out loud that the effort fits. If not, it suggests /shape and stops.
2. **Chart the map (first session).** The owner agrees a bounded destination, one V1 or one epic. One or two breadth-first rounds surface everything, which is sorted: precise questions become tickets, questions not yet sharp stay as fog, things beyond the destination go to out of scope, technical questions go to `For /blueprint`. The agent writes `.scratch/<effort>/map.md` and one file per ticket, and starts research tickets in parallel subagents.
3. **Work a ticket (each later session).** The agent takes the ticket the owner names, or the first frontier ticket, and resolves it by type:
   - grilling: short rounds with options and a recommendation, ending in the owner's "ок";
   - research: a subagent writes a cited finding;
   - spike: throwaway code under `.scratch/<effort>/spikes/`, and the owner picks the option;
   - task: manual work that blocks a decision.

   It records the answer, drafts an ADR if the threshold is met, and revises the dependent tickets and fog. One decision per session; research tickets are the exception.
4. **Reopen decisions append-only.** A changed decision gets a new `Revisit:` ticket, and the old line is struck through.
5. **Converge (map gate).** When the frontier and fog are empty, the agent writes `docs/capability-map.md`, every line tracing to a ticket or ADR draft, and posts a short gate on the map. On an explicit "ок" the map is approved, ADR drafts move to `docs/adr/`, and the turn ends. The owner starts the first epic; on greenfield its /blueprint Gate 1 also lays the foundation. A decision destination ends at the map gate with its ADRs, no epics; a migration is one feature on the medium path.

## Inputs and outputs

| Reads | Writes |
|---|---|
| `GLOSSARY.md`, ADRs, `AGENTS.md`/`CLAUDE.md`, code | `.scratch/<effort>/map.md`, `issues/NN-<slug>.md`, `research/NN.md` |
| `docs/capability-map.md` (if present) | `.scratch/<effort>/spikes/` (throwaway code), `.scratch/<effort>/adr/` drafts |
| An existing `.scratch/<effort>/` map | `GLOSSARY.md` (confirmed terms) |
| Answers the owner brings back from addressees | `docs/capability-map.md` and `docs/adr/` at convergence |

## Borrowed

| From | Source skill | What we took |
|---|---|---|
| Matt Pocock | `wayfinder` | Map of decision tickets, destination first, fog of war, frontier, one decision per session (research excepted), Decisions so far, Out of scope, HITL vs AFK ticket types, "no fog, no map" |
| Matt Pocock | `grilling` | Grilling tickets use the round format with a recommended answer to each question |
| Addy Osmani | `spec-driven-development` | Capability map (stable module ids, acyclic dependencies, build order); several independently testable capabilities as the entry criterion |

**Changed or left out:**
- A strict boundary: product decisions and constraints are tickets here; technical choices go to /blueprint.
- Notes can never grant permission to build. Pocock lets Notes carry execution into the map, which lets the agent authorise itself.
- Spike instead of prototype: throwaway code in `.scratch/`, and only the owner picks the option.
- Reopening a closed decision is append-only, through a `Revisit:` ticket.
- Local files instead of an issue tracker; a short map gate at convergence.

## See also

- /shape — the first step of each epic, and the choice when there is no fog.
- /blueprint — reads the capability map; the first epic's Gate 1 lays the foundation.
- `domain-and-adr` — glossary and ADR rules used when recording decisions.
