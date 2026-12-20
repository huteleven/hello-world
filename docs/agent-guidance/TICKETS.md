# Tickets: the complete history

**Anyone, person or agent, must be able to open any ticket and see its whole
story:** what was asked, what was decided and by whom, how it was designed,
built, reviewed and tested, and when it was released. The ticket is the
record. If it isn't on the ticket, it didn't happen.

## What GitHub records by itself

Every label change, assignment, linked pull request, mention from another
ticket, and closing appears in the ticket's timeline, **with who and when**.
Agents appear under their bot names, so it's always clear whether a person
or an agent did something.

## The rules

1. **One ticket per piece of work.** Never reuse a closed ticket for new work.
   If a released fix comes back broken, open a new `bug` ticket that links
   the old one.
2. **Everything about the ticket goes on the ticket.** A decision made in
   Teams, a meeting or an email is posted on the ticket by whoever made it
   (or heard it): `**Owner · decision** (from Teams, Dec 19): ...`. Never only
   in a chat.
3. **One comment per step, starting with its heading** (table below), so
   the history can be scanned top to bottom.
4. **Never edit or delete someone else's comment, and don't rewrite history.**
   Correct a mistake with a new comment. Closed tickets are never deleted.
   The ticket's description stays the original request.
5. **Links go both ways.**
   - A pull request says `Ticket: #<n>`, and commit messages start with
     `#<n>`. GitHub then shows them on the ticket.
   - A found problem says "Found while working on #<n>", and the original
     ticket gets "Found and logged #<m>".
   - A duplicate is closed with a link to the ticket that's kept.
   - A ticket split into smaller ones lists them, and each links back.
6. **Write the substance in the comment, not only a link.** Job logs and
   saved screenshots on GitHub **expire** (90 days by default). A comment
   that only says "see the log" loses its meaning. Summarize what happened;
   the link is extra.
7. **No secrets or real customer data on a ticket,** ever. Not in text, logs
   or screenshots.
8. **Read the whole ticket before acting:** `gh issue view <n>` (the request
   and labels), then `gh issue view <n> --comments` (every comment; when run
   by an agent it doesn't show the request). The latest Owner decision wins
   over anything earlier.

## Ready and done

**Ready** (before the Owner adds `ready`): the write-up says what changes, what
doesn't, and how we'll know it works (the acceptance checks); the screen
design is approved if a screen changes; no open questions; nothing blocking;
small enough for one pull request (otherwise split into linked tickets).

**Done** (`released`): merged with CI green, reviewed, human-checked if
flagged, walked by the Tester, released, and the ticket's comments tell the
whole story.

## Ownership, titles and upkeep

- **One person answers for each active ticket:** its GitHub assignee (the
  Owner if no one is assigned). Agents work on it; a person owns it.
- **Titles say the specific problem or result:** "Show an error when the
  coupon has expired", not "Checkout bug". The Manager may rewrite a vague
  title in its write-up (the old title stays in the timeline).
- **Monthly, the Owner reviews** open tickets with no activity for 90 days:
  close them (with a comment why), or re-prioritize. A person does this; no
  automatic closing.
- **Every quarter,** check the labels still mean what they say.

## Comment headings

Every comment starts with **`**<Who> · <what>**`** on its own line.

| Heading | Posted by | When |
|---|---|---|
| `**Manager · write-up**` (`round 2`, ...) | Manager | The ticket is written up, with any questions first |
| `**Designer · design**` (`round 2`, ...) | Designer | A screen design is ready |
| `**Design reviewer · approved**` / `**· changes**` | Design reviewer | After reviewing a design |
| `**Owner · decision**` | Owner | Any decision or answer, including ones made elsewhere |
| `**<Role> · question**` | Coder, Tester | It needs the Owner (with `needs-owner`). The Manager and Designer put their questions in their write-up or design instead |
| `**Coder · pull request**` | Coder | Pull request opened: link and one-line summary |
| `**Coder · fixes**` | Coder | Returned work done: one line per item fixed |
| `**Reviewer · approved**` / `**· changes (round N)**` | Reviewer | Review finished (on the pull request and a short copy on the ticket) |
| `**CI · failed**` | Dispatcher | CI failed on the pull request |
| `**Human check · passed**` / `**· problems**` | The person checking | After clicking through |
| `**Tester · report**` | Tester | The walk is done |
| `**<Role> · found**` | Any role | "Found and logged #<m>" |
| `**<Role> · stopped**` | Any role's job | The job ended without finishing; why, and the log link |
| `**Released in vX.Y.Z**` | Release script | The ticket is released and closed |

## Reading a ticket's story

From the top: the request (the description), then the comments in order. The
labels show where it is **now**. A good ticket can be understood months later
by someone who was never involved.

**If you use Jira or Azure DevOps instead,** the same rules apply: comments
with the same headings, links between items, and decisions recorded on the item.
