# Releasing

How a set of finished tickets becomes a release people can use, with notes
they can read. **Only the Owner releases.** Agents never do.

## The rules

1. **Release the latest `main`.** Everything merged is in the release.
2. **Nothing goes out unchecked.** Every ticket in the release is `tested`, CI
   is green on that exact commit, and a person has walked every critical
   workflow. If something merged isn't checked yet, **wait for it**. Don't
   ship it with a note saying "not tested".
3. **Notes are for the people who use the app,** in plain words: what's new,
   what's better, what's fixed. Not code, not ticket jargon.
4. **Every release can be traced:** a version number, the exact commit, and
   the tickets in it.

## Version numbers

`v<major>.<minor>.<fix>`, for example `v1.4.0`.

| Release has | Change | Example |
|---|---|---|
| Only fixes | the last number | `v1.4.0` → `v1.4.1` |
| Anything new or changed | the middle number, last back to 0 | `v1.4.1` → `v1.5.0` |
| A big change people must prepare for | the first number | `v1.5.0` → `v2.0.0` |

## Step by step

**1. Prepare** (checks and a draft; changes nothing):
```powershell
.\scripts\release.cmd prepare
```
It checks:
- CI is green on the latest `main` commit;
- no ticket is still `testing` (merged but not yet walked by the Tester) or
  `human-testing`. If any is, **it stops: wait for them**;
- which tickets are `tested`: those go in this release.

Then it suggests a version number and writes a **draft of the notes** in
your Documents folder, under `release-notes`, grouped as below, with each
ticket's title.

**2. Write the notes.** Open the draft and rewrite each line for the people
who use the app: what changed for *them*. You can ask Claude Code to do the
first pass:
```
Rewrite the release notes draft at <path> for the app's users. Follow the tone
of voice and wording rules in docs/DESIGN-STANDARDS.md. One line per item,
saying what changed for the person. Keep the hidden tickets line at the top as is.
```
Read the result yourself. **You approve every word that goes out.**

| Section | Tickets | Write it as |
|---|---|---|
| **New** | Requests that add something | "You can now download your invoice as a PDF." |
| **Improved** | Requests that change something that existed | "The customer list now loads twice as fast." |
| **Fixed** | `bug` tickets | "Saving a greeting with an apostrophe no longer shows an error." |
| **Behind the scenes** | `cleanup` tickets | One line with how many. Users don't need details. |

The draft puts every request under **New**. Move any that change something
existing to **Improved**.

**3. Smoke-test the critical workflows.** Walk every critical workflow listed
in `docs/agent-guidance/TESTING.md` on the release version, in a test
environment, **not production**, using the steps in each workflow's
process guide. Anything wrong stops the release: fix it (a `p1` ticket), or
wait.

**4. Publish:**
```powershell
.\scripts\release.cmd publish -Version 1.5.0
```
It checks everything again, and stops if anything changed since the draft:
a new commit on `main`, a different set of tickets. Then it asks you to type
the version to confirm, and:
- creates the **GitHub Release** `v1.5.0` on that exact commit, with your notes;
- moves each ticket from `tested` to `released`, comments "Released in v1.5.0",
  and closes it.

**5. Deploy.** Put the release where people use it. **This step is
different for every project.** Write it here when the project has somewhere
to deploy to:

> *(No deployment for hello-world: the GitHub Release is the release.)*

**6. Tell people.** Post the notes (or their link) where users and the team
will see them, for example the Teams channel.

## If a release goes wrong

- **Small problem:** a `p1` bug ticket, fixed and released as the next fix
  version (`v1.5.1`). It goes through the normal process, just first in line.
- **Serious problem** (data, money, people locked out): deploy the previous
  release again (its tag is on GitHub), **then** fix it. Tell the Owner
  straight away; the Owner decides.
- **Never** fix directly in production or skip the checks to go faster.
