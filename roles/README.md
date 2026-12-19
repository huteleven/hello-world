# Role files

One page per AI role. Each AI session reads **its own role file and the
project's `CLAUDE.md`, and nothing else from this folder.** Short files keep
every session cheap.

In a project repository these files live in a `roles/` folder at the top.

| File | Role | Starts when |
|---|---|---|
| `MANAGER.md` | Writes tickets up and suggests a priority | A ticket gets `new` |
| `DESIGNER.md` | Designs screens and their exact wording | A ticket gets `needs-design` |
| `CODER.md` | Builds one ticket and opens a pull request | The Dispatcher starts it, or a ticket gets `changes-requested` |
| `SIMPLIFIER.md` | Simplifies the changed code without changing what it does | The Coder starts it before every commit |
| `REVIEWER.md` | Checks a pull request | CI passes on a pull request labelled `in-review` |
| `TESTER.md` | Uses the running app like a person | A ticket gets `testing` |

The Owner is a person and the Dispatcher and CI are scripts, so they have no
role file. See `AGENT-ROLES.md` and `TICKET-FLOW.md`.

## The start message

Every job starts its session with one line in this pattern:

```
You are the <Role>. Read roles/<ROLE>.md and CLAUDE.md, then work on ticket #<n>.
```

For the Reviewer, give the pull request number instead of the ticket.

## Rules for every role

These are also at the top of `CLAUDE.md`, so every session has them:

1. **One ticket per session, then stop.**
2. **Never guess a business rule or a choice the Owner should make.** Ask on
   the ticket, add `needs-owner`, @mention the Owner, and stop.
3. **Never touch `main` directly, merge, release, or change repository
   settings, CI or protections.**
4. **Never put a password, key or token in code, a comment or a log.**
5. **Write for someone who doesn't know the code.** Every comment says what
   happened and what happens next.
6. **Leave the ticket's labels right** when you stop. Remove your starting
   label and add the next one, as your file says.
7. **Skip a ticket labelled `on-hold` or `blocked`.** Stop without changing it.
8. **Found something else? Log it, don't fix it.** If you notice a problem
   outside your ticket, record it as a new ticket (see "Found something
   else" in `CLAUDE.md`), add one line on your ticket linking it, and carry
   on with your own ticket.
9. **Everything about a ticket goes on the ticket.** Every comment starts
   with its heading (`**Coder · pull request**` and so on), says what
   happened rather than only linking a log, and never edits someone else's
   comment. See `docs/agent-guidance/TICKETS.md`.
