Ticket: #

## What changed

<!-- In plain words: what a person will notice, then the main code changes. -->

## Behavior changes

<!-- "None" unless the ticket asks for one. Otherwise list each change in
     what the app does, and the ticket or Owner decision that allows it. -->

## Look closely at

<!-- For the person approving and merging. Every place where the code decides
     something the ticket or design didn't spell out, a condition (an `if`)
     was added or changed in a business rule, or you're not sure the rule is
     right. For each: the file and method, what it does now in plain words,
     and what you're unsure of. Write "Nothing" only if there's truly nothing. -->

## How it was checked

- **Build:** <!-- passed / failed -->
- **Tests run:** <!-- which ones, and why they cover this change -->
- **New or changed tests:** <!-- names, and what each proves -->
- **App run and looked at:** <!-- yes, and what you tried / not needed (no screen change) -->

## Screenshots

<!-- Before and after for any screen change, including a phone-sized screen.
     No passwords or real customer data. Delete if no screen changed. -->

## Simplifier

<!-- Its report: what it changed and why, or "No changes needed".
     Note anything you undid, and why. -->

## Places affected

<!-- For cleanup or shared-component changes: every screen or feature that
     uses the changed code, so the Tester checks each one. Otherwise delete. -->

## Database changes

<!-- Delete if nothing in the database changes. See docs/agent-guidance/DATABASE.md. -->

- **What it changes:** <!-- each script's file name, what it changes, and the ticket that wants it -->
- **Runs before or after the code is released:** <!-- and why: an "add" runs before, a "remove" after no released code uses it -->
- **Tested on a fresh database:** <!-- built from every script in order; ran once; refused a second run; undo worked; ran again -->
- **Undo:** <!-- the undo script, or why there isn't one and what to restore from -->
- **Large tables:** <!-- does it touch or lock a large table, and for how long? Or "No" -->
- **Who runs it, and when:** <!-- the Owner, at release -->

## Found and logged

<!-- New tickets logged while working on this, or "None". -->

## Checklist

- [ ] Does only what the ticket asks
- [ ] Wording matches the Designer's comment exactly
- [ ] Every change has a test that fails without it; no test removed or weakened
- [ ] Follows `docs/agent-guidance/` (coding standards, reuse rules)
- [ ] No passwords, keys or tokens
