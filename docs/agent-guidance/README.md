# Agent guidance

The project's standards and how its business processes work. Every role
follows these; the Reviewer checks against them.

**Read only what your ticket touches.** Loading every guide into every session
wastes tokens and buries the rules that matter. `CLAUDE.md` has the table of
which guide to read when.

| File or folder | Read it when |
|---|---|
| `TICKETS.md` | Always: how every ticket keeps its complete history |
| `CODING-STANDARDS.md` | Always, if you write or review code |
| `TESTING.md` | Always, if you write, review or test code: the test layers, regression, critical workflows |
| `REUSE-AND-DEDUPLICATION.md` | Always, if you write or review code, and the Simplifier always |
| `DATABASE.md` | Your ticket changes the database: its tables, columns, indexes, or its data through a script |
| `shared-components/` | Your ticket builds or changes a screen |
| `business-processes/` | Your ticket touches a process listed there (payments, orders, fulfillment...) |

## Keeping guidance useful

- **One topic per file, a page or two each.** Split a file that grows past that.
- **Rules, not essays.** Each rule says what to do, and why in one line.
- **Every rule earns its place.** Add one when a real mistake happened or a
  decision was made, and say which ticket.
- **Only the Owner approves a change** to these files. Any role can propose
  one on a ticket.
- **When the code and a guide disagree,** stop and ask the Owner. Don't guess
  which is right.
