# Work added during the build

Read when the owner asks for more during a build, or a subagent or a check shows missing work that no package covers.

- **The owner asks for more** ("add X"): inside the signed design → append a package by [tasks-queue.md](tasks-queue.md), `Source: owner`, the owner's words as `Approved:`, into the earliest wave its dependencies and file zone allow; tell the owner one line. It changes a scenario, contract, invariant or interface → escalation, next step /blueprint.
- **A blocker that is missing work** (a subagent or a check shows something nothing can go on without, and no package covers it): append it as `Source: blocker`, `Status: needs owner`, and ask at once, as an escalation. The owner's answer approves or drops it; the packages behind it wait, the rest go on.
