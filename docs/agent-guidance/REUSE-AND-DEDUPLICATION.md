# Reuse and deduplication

The same rule written in two places drifts apart, and then one of them is
wrong. These rules keep each piece of logic in one place.

## Before writing anything new
1. **Search for it first:** a class, method or component that already does
   this or nearly this. Search by what it does ("format date", "send email"),
   not only by a name you'd guess.
2. **Check `shared-components/`** for screen pieces.
3. **If something nearly fits,** extend it carefully, or ask on the ticket.
   Don't copy it and change the copy.

## One owner per rule
- **Each business rule lives in exactly one place:** one method or one
  validator. Everything that needs the rule calls that place.
- **A check that every writer of a record must pass** goes in one shared
  validator for that record, called by every command that saves it.
- **Settings and lists** (statuses, types, limits) are defined once, not
  typed out again in each file.

## When to combine, and when not to
| Combine | Leave separate |
|---|---|
| The same logic in two or more places that must always change together | Code that looks alike but follows different rules that may change separately |
| Copy-pasted blocks that differ only by a value | A combined version that would need many on/off switches to cover each case |
| The same text or format written out in several screens | Anything outside your ticket's changed code (suggest a ticket instead) |

**Rule of three:** two similar pieces can stay; at the third, combine them.

## Keeping the whole project DRY as it grows

DRY means "Don't Repeat Yourself": each piece of knowledge lives in one place.
The Simplifier keeps **new** changes DRY. Duplication that's already in the
project is handled in four steps.

**1. Notice it: log it, don't fix it.** Any role that spots duplication outside
its ticket logs a `cleanup` ticket (see "Found something else" in `CLAUDE.md`)
and carries on. Never clean up inside another ticket's pull request.

**2. Measure it (no AI, no tokens).** CI runs a duplicate-code finder on every
pull request and reports how much repeated code the project has, and whether
this change added any. Nothing fails at first. We watch the trend, and later
set a limit for new duplication.

**3. Decide when.** The Owner adds `ready` to cleanup tickets at these moments:

| When | Why |
|---|---|
| **Before a feature in that area** | Clean the path you're about to build on. The feature is then smaller and safer. |
| **At the third copy** | Two similar pieces can stay; the third means it's a real pattern. |
| **After each release** | Pick the top few cleanup tickets for the next round. A steady share, for example one ticket in five. |
| **When a bug was fixed in one copy but not the others** | That's the cost of duplication showing up. Combine now. |

**Not** in the middle of a feature, **not** in the same pull request as a
behavior change, and **not** because a Coder happens to be free.

**4. Do it safely.** A cleanup ticket is worked like any other, with these rules:
- **Behavior stays exactly the same.** The ticket says so, and the Reviewer checks it.
- **Tests first.** If the duplicated code isn't covered by tests, add tests
  for its current behavior *before* combining, then combine, and the same
  tests must still pass.
- **One duplication per ticket.** Small pull requests are easy to review.
- **List every place that used the old copies** in the pull request, so the
  Tester checks each one.
- **`human-check`** (added by the Owner) if it touches a business process (payments, orders...) or
  a shared component used on many screens.

## What the Simplifier looks for in changed code
- Code that duplicates something that already exists elsewhere.
- Copy-pasted blocks within the change.
- A new helper that does what an existing helper already does.
- Hard-coded values that already have a named setting or constant.
- Logic in a `.razor` page that belongs in a service.
- Dead code, unused variables and leftover debugging.
- Over-complicated code a simpler form would make clearer, with the same behavior.

It changes only code the ticket changed, and never what the code does.
