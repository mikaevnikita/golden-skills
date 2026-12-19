# Map and tickets: local format

Everything lives in `.scratch/<effort>/` (gitignored):

```
.scratch/<effort>/
  map.md                 the map: an index, loaded once per session
  issues/NN-<slug>.md    one file per ticket, numbered from 01, never one combined file
  research/NN.md         findings of research ticket NN
  spikes/NN-<slug>/      throwaway spike code for ticket NN
  adr/NNNN-<slug>.md     ADR drafts, moved to docs/adr/ on the map gate
```

## map.md

The map is an **index, not a store**. A decision lives in exactly one place, its ticket; the map gives a one-line gist and a link. Open tickets are not listed here: they are found by scanning `issues/`.

```markdown
# Map: <effort>
Status: charting | working | converged <date>

## Destination
<one or two lines: what reaching the end of this map looks like (approved capability map, a decision, a migration done). Bounded: one V1 or one epic. Approved by the owner on <date>.>

## Notes
<domain; standing preferences of the owner for this effort; greenfield or brownfield and the given stack. Never permission to build: see "Plan, don't do".>

## Decisions so far
<!-- one line per resolved grilling / spike / task ticket, in resolution order -->
- [<ticket name>](issues/NN-<slug>.md): <one-line gist of the answer>
- ~~[<ticket name>](issues/NN-<slug>.md): <old gist>~~ superseded by [Revisit: <ticket name>](issues/MM-<slug>.md)

## Not yet specified
<!-- the fog: in-scope questions you can tell are coming but cannot phrase sharply yet. Loose is fine. A patch that graduates into tickets is deleted from here. -->
- <area>: <the suspected question, what it hangs on>

## Out of scope
<!-- beyond the destination; never graduates. A closed out-of-scope ticket is linked here, not in Decisions so far. -->
- <gist> — <why it is out of scope> ([<ticket name>](issues/NN-<slug>.md) if a ticket existed)

## For /blueprint
<!-- technical questions surfaced on the way; not ticketed, not answered here -->
- <question> — <where it came from>
```

**Refer by name.** In everything the owner reads (chat, Decisions so far), call a ticket by its name, linked; never a bare `NN` or a wall of numbers.

**Fog or ticket?** The test is whether you can state the question precisely *now*, not whether you can answer it now. Sharp but blocked → ticket. Not sharp yet → fog. One fog patch may graduate into several tickets, or none. Nothing sits in two places: what is decided, ticketed or out of scope is not fog.

## issues/NN-<slug>.md

```markdown
# <name: short, reads as the question>
Type: grilling | research | spike | task
Status: open | claimed | resolved | out-of-scope
Blocked by: 02, 05          <!-- or "—" -->
Addressee: owner            <!-- or the person/role who can answer; the owner takes the question to them -->
Superseded by: —            <!-- set only when a Revisit ticket replaces this answer -->

## Question
<the one decision or investigation this ticket resolves, sized to one session. Why it matters, in one line, only if that is not obvious.>

## Answer
<!-- appended on resolution -->
<the decision in the owner's words, or what was done / found; links to research/NN.md, spikes/NN-<slug>/, adr drafts>

## Comments
<!-- optional; appended, never rewritten -->
```

## Operations

- **Unblocked**: every ticket listed in `Blocked by:` is `resolved`.
- **Frontier**: tickets that are `open` and unblocked; first by number wins unless the owner names one.
- **Claim**: set `Status: claimed` and save before any work.
- **Resolve**: append `## Answer`, set `Status: resolved`; for grilling, spike and task add the line under **Decisions so far**. A research ticket gets no line there: its finding enters the map through the grilling it blocks.
- **Out of scope**: set `Status: out-of-scope`, add a line under **Out of scope**, never under Decisions so far.
- **Revisit**: a new ticket `Revisit: <old name>`, type grilling, whose Question states what changed; the old ticket gets `Superseded by: NN`; the old Decisions-so-far line is struck through with a pointer. Answers are never edited in place.
- **Numbering**: new tickets take the next free number; numbers are never reused.
