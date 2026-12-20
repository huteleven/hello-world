# Hello World

A small .NET Blazor web app used to practice our development process. Every AI
session in this repository reads this file first, then its role file in
`roles/`.

**Owner:** @matttsnyder1-h11. Ask questions and send approvals to this name.
**Design reviewer:** @matttsnyder1-h11. Reviews screen designs on
`design-check` tickets. Can be the same person as the Owner.

## Rules for every session

1. **One ticket per session, then stop.**
2. **Never guess a business rule or a choice the Owner should make.** Ask on
   the ticket, add `needs-owner`, @mention the Owner, and stop.
3. **Never touch `main` directly, merge, release, or change repository
   settings, CI (`.github/`) or protections.**
4. **Never put a password, key or token in code, a comment or a log.**
5. **Write for someone who doesn't know the code.** Every comment says what
   happened and what happens next.
6. **Leave the ticket's labels right** when you stop, as your role file says.
7. **Skip a ticket labelled `on-hold` or `blocked`.** Stop without changing it.
8. **Found something else? Log it, don't fix it.** If you notice a problem
   outside your ticket, record it as a new ticket (see "Found something
   else" below), add one line on your ticket linking it, and carry
   on with your own ticket.
9. **Everything about a ticket goes on the ticket.** Every comment starts
   with its heading (`**Coder · pull request**` and so on), says what
   happened rather than only linking a log, and never edits someone else's
   comment. See `docs/agent-guidance/TICKETS.md`.

## Build, test, run

From the top folder of the repository:

| To | Run |
|---|---|
| Build | `dotnet build` |
| Run all tests | `dotnet test` |
| Run one test class | `dotnet test --filter GreetingTests` |
| Start the app | `dotnet run --project src/HelloWorld --launch-profile http` (always http://localhost:5283; Ctrl+C stops it) |
| Try a pull request's version | `gh pr checkout <number>`, then start the app |

CI runs `dotnet build` and `dotnet test` on every pull request. A pull request
can't merge until CI is green ✅.

## Where things are

| Folder | Holds |
|---|---|
| `src/HelloWorld/` | The app |
| `src/HelloWorld/Components/Pages/` | One `.razor` file per page |
| `src/HelloWorld/Components/Layout/` | The menu and page frame |
| `tests/HelloWorld.Tests/` | The tests (xUnit) |
| `roles/` | One job description per AI role |
| `docs/DESIGN-STANDARDS.md` | Brand, wording and screen patterns |
| `docs/agent-guidance/` | Coding standards, reuse rules, shared components, business processes |
| `.github/` | CI and templates. **Don't change.** |

## What to read for your ticket

Read **only** the guides your ticket touches, to keep sessions short.

| If your ticket... | Read |
|---|---|
| Anything (every role) | `docs/agent-guidance/TICKETS.md` (how comments and links keep each ticket's history) |
| Writes or reviews code | `docs/agent-guidance/CODING-STANDARDS.md`, `REUSE-AND-DEDUPLICATION.md` and `TESTING.md` |
| Tests the app (Tester) | `docs/agent-guidance/TESTING.md` |
| Builds or changes a screen | `docs/DESIGN-STANDARDS.md` and `docs/agent-guidance/shared-components/README.md` |
| Touches a business process | That process's guide in `docs/agent-guidance/business-processes/` |
| Changes the database (its structure, or its data through a script) | `docs/agent-guidance/DATABASE.md`, **before** you write or review any database change |

Screen wording comes word for word from the Designer's comment on the ticket.

## Before every commit

The Coder runs the **Simplifier** (`roles/SIMPLIFIER.md`) as a fresh
sub-session on the changed code, then reruns the tests. No commit without it.

## Found something else

When you notice a problem that isn't part of your ticket (a bug, confusing
wording, duplicated code), **don't fix it, and don't stop your ticket for it.**

1. **Check it isn't already logged:** `gh issue list --search "<a few words>" --state open`.
   If it is, add a comment there with what you saw, and skip step 2.
2. **Log it** with `gh issue create`, using the labels and the headings of
   the matching template in `.github/ISSUE_TEMPLATE/`:
   - `2-bug.md` (labels `new`, `bug`) when something's wrong;
   - `3-cleanup.md` (labels `new`, `cleanup`) when it works but is duplicated
     or messy.

   Fill in "Found while" with your ticket and role.
3. **Note it on your ticket** in one line: "Found and logged #<new>." Then
   carry on.

**Only two exceptions:**
- **It stops your ticket working:** your ticket can't be finished until it's
  fixed. Log it, then add `blocked` to your ticket naming the new ticket, and stop.
- **It's dangerous now:** data being lost or exposed, wrong charges, a
  security hole. Log it with `p1` suggested in the text, @mention the Owner on
  it straight away, then carry on.

Logged tickets go through the normal flow. Nobody works on them until the
Owner adds `ready`.

## Branches, commits, pull requests

- Branch: `ticket-<number>-<two-or-three-words>`, from the latest `main`.
- Commit message: starts with the ticket number, for example `#12 Greet the user by name`.
- Pull request: fill in every heading of `.github/pull_request_template.md`
  (it's used automatically on github.com; from the command line, write the
  body with the same headings).

## Ticket labels

`new` → `needs-design` → (`design-review`) → `needs-owner` → `ready` → `coding` → `in-review`
→ (`changes-requested`) → (`human-testing`) → `approved` → `testing` →
`tested` → `released`.
Any time: `on-hold`, `blocked`, `needs-owner`. Flags: `design-check`, `human-check`, `p1`/`p2`/`p3`.
Your role file says which ones you set.
