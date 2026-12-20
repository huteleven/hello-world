# Testing

What gets tested, by whom, and when. The Coder, Reviewer and Tester all
follow this.

## The layers

| Layer | What it proves | Written by | Runs | Uses AI? |
|---|---|---|---|---|
| **Unit tests** | One piece of logic gives the right answer, including wrong input and edge cases | Coder, with every change | Coder before commit; CI on every pull request | No (once written) |
| **Integration tests** | The pieces work together: a service with the real database, a page with its service, an API end to end | Coder, when a change crosses pieces | Same | No |
| **Critical workflow tests** | Each critical workflow (below) works from start to finish in a real browser | Coder, when a ticket builds or changes one | CI on every pull request | No |
| **Tester's walk** | It works and makes sense **to a person**: wording, order of steps, corrections, phone-sized screens | Nobody: it's a session, not a file | After merge, on each ticket | Yes |
| **Human check** | A person agrees, before merge | A person | On `human-check` tickets | No |

**Written tests are the safety net; the Tester's walk is the second pair of
eyes.** Tests catch what used to work and broke. The walk catches what
was never right in the first place: a confusing message, a missing step, a
screen that doesn't fit a phone.

**Hard-to-reach states in the walk** (the browser refusing to save, a slow
connection, another time zone, a fixed date): it's fine to simulate them
inside the test browser, as long as the report says which ones were
simulated. Never change the app's code or settings to reach them.

## Regression testing: every pull request, every time

A **regression** is something that used to work and broke. Our regression
testing is **the whole automated suite** (unit, integration and critical
workflow tests), and it runs:

- **On every pull request,** in CI. Nothing merges with a ❌.
- **On `main` after every merge,** in CI, so a problem caused by two changes
  together shows up straight away.

So it isn't a separate phase; it happens on every change. Two rules keep it
strong:

1. **Every bug fix starts with a test that shows the bug.** The Coder writes
   a test that fails because of the bug, then fixes it, and the test passes.
   That bug can never quietly come back.
2. **A test that sometimes fails is fixed, never ignored.** It gets a `bug`
   ticket. A suite nobody trusts stops protecting anything.

## Critical workflows

A **critical workflow** is one where a mistake costs money, loses data,
locks people out, or reaches customers: for example signing in, taking a
payment, placing an order, sending an invoice. **Each project lists its own**
in the table below, with the Owner's approval.

| Critical workflow | Its process guide | Its tests |
|---|---|---|
| *(none yet in hello-world)* | | |

**Extra protection for critical workflows:**

| When | What happens |
|---|---|
| **Always** | Each one has **end-to-end tests** in a real browser covering the normal path **and** the main correction paths (cancel, edit, try again). They run in CI on every pull request. |
| **A ticket touches one** | The Owner normally adds `human-check`. The Coder updates its tests in the same pull request. The Reviewer checks they cover the change. |
| **The Tester's walk** | Walks the **whole** critical workflow, not just the changed screen, because a change in one step can break a later one. |
| **Before a release** | See below. |
| **It has outside services** (payments, email, shipping) | Tests use the service's **test mode** or a stand-in, never a real charge or a real customer email. The process guide says which. |

## Before a release

1. CI is green on the `main` commit being released.
2. Every ticket in the release is `tested` (the Tester's walk passed).
3. **A person walks every critical workflow** on the release version, in a
   test environment, not production: a short "smoke test". The steps are in each
   workflow's process guide.
4. Anything that fails stops the release. It's fixed, or the release moves
   to an earlier commit.

**Never "release now and test later."** Everything in a release has been checked.

## For the Coder

- Write tests **with** the change, in the same pull request.
- **Bug ticket:** first the test that shows the bug, then the fix.
- **Cleanup ticket:** tests of today's behavior first, then the change, and
  the same tests must pass.
- **Critical workflow touched:** update its end-to-end tests too.
- Before committing, run the tests that cover your change. If you touched a
  critical workflow, also run its end-to-end tests. CI runs everything.

## For the Reviewer

Send it back if:
- a change has no test that would fail without it;
- a bug fix has no test showing the bug;
- a critical workflow changed and its end-to-end tests didn't;
- any test was deleted, skipped or weakened.

## Setting up end-to-end tests

When a project gets its first critical workflow, add a browser test project
(Playwright for .NET, with xUnit) and a CI step that starts the app and runs
it, the same way the Tester's job does. Until then, CI runs the unit and
integration tests.
