# Coding standards

How code is written in this project. **Each project sets its own;** these are
the starting set for a .NET Blazor app. Change them for the project's needs,
with the Owner's approval.

## Readable first
- A new developer must be able to follow it. Prefer plain code over clever code.
- **Names say what things are:** `customerName`, `IsOverdue()`, not `cn`, `Check()`.
- **Short methods** that do one thing. If you need "and" to describe it, split it.
- **Comments explain why,** not what. Remove comments that repeat the code.
- Follow the .NET naming conventions: `PascalCase` for classes, methods and
  properties; `camelCase` for local variables and parameters; `_camelCase`
  for private fields.

## Where code goes
- **Business logic lives in plain C# classes** (services), not in `.razor`
  pages, so it can be tested. A page shows things and calls a service.
- **One class per file,** named the same as the class.
- **Check rules on the server,** not only by hiding a button. Hiding a button
  is for convenience; the server is what enforces.

## Data and safety
- **Never trust input.** Check it on the server before using or saving it.
- **No passwords, keys or tokens in code or settings files** checked into the
  repository. Use the approved secret store.
- **Save related changes together** (one transaction) so a failure can't leave
  half a change saved.
- **Never retry a payment, order or other outside action whose result is
  unknown.** Check its status first. A second send can charge twice.

## Errors and logging
- **Log the full error** with `logger.LogError(exception, "What we were doing")`.
  Never log only the error's type or a generic message.
- **Show the person a plain message** that says what happened and what to do
  next (see `../DESIGN-STANDARDS.md`).
- Mask secrets in logs. Never log card numbers, passwords or tokens.

## Tests
- **Every change has a test that fails without it.**
- Test what a person would notice (the result), not how the code is arranged
  inside.
- Name tests as a sentence: `SavingAnEmptyNameShowsAnError`.
- Cover the ordinary correction too: edit, cancel, try again. Not only the
  "refused" path.

## Changing code
- **Smallest change that does the ticket.** No tidying of unrelated code;
  suggest it as a new ticket.
- **Use what already exists** before writing something new (see
  `REUSE-AND-DEDUPLICATION.md`).
- **Don't change shared code for one screen's needs** without checking every
  other place that uses it.
- **Keep business behavior the same** unless the ticket says to change it. A
  technical fix must not quietly change who gets charged, notified or blocked.
