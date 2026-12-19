# Shared components

Screen pieces used across the app, such as a page header, a search box, a
confirm dialog or a status badge. Use these so every screen looks and behaves
the same way.

**Read this when** your ticket builds or changes a screen.

## The list

| Component | Where | Use it for | Guide |
|---|---|---|---|
| *(none yet)* | | | |

Add a row when a shared component is created. Each component with options or
rules gets its own short guide in this folder, named after it (for example
`CONFIRM-DIALOG.md`).

## Using a shared component
- **Use it as it is.** Pass it what it needs through its parameters.
- **Don't copy it** into a page to change it a little.
- **If it doesn't quite fit,** ask on the ticket. Changing it affects every
  screen that uses it.

## Changing a shared component
1. Find every place that uses it (search for its name).
2. Make the change work for all of them, or ask the Owner first.
3. Add or update its tests.
4. List every screen affected in the pull request, so the Tester checks them.
5. Update its guide and the table above.

## Making a new shared component
Only when the same screen piece is needed in **three or more** places (see
`../REUSE-AND-DEDUPLICATION.md`), or when the Designer's standards call for it.
- Put it in `src/HelloWorld/Components/Shared/`.
- Follow `../../DESIGN-STANDARDS.md`.
- Add a row above and, if it has options, a short guide.

## A component guide covers
- What it's for, and when *not* to use it.
- Its parameters, with an example.
- The wording it shows, and where that wording comes from.
- Anything that must be true for it to work (for example, the page must be
  signed in).
