# Developer: start here

Welcome. This page takes you from a new laptop to your first fix merged,
usually in one day. Do the steps in order. Each ends with a **Check:**. If one
fails or this page is unclear, tell the Owner: that's a gap we fix.

## How we work, in one minute

We build with **AI agents** in a fixed process. Every piece of work is a
**ticket** (a GitHub issue). Its **labels** say where it is:

```
new → (needs-design) → (design-review) → needs-owner → ready → coding → in-review
    → (changes-requested) → (human-testing) → approved
    → (merged) → testing → tested → released
```

- The **Owner** decides what's built, says "go" (`ready`), merges and releases.
- AI roles do the rest: the **Manager** writes tickets up, the **Designer**
  designs screens, the **Coder** builds, the **Simplifier** tidies, the
  **Reviewer** checks, the **Tester** tries the app.
- **CI** builds and tests every pull request automatically.
- **You** run and guide Coder sessions on your tickets, answer their
  questions, click through changes marked `human-check`, and spot what the
  agents miss.

Every role's job is written in `roles/`. The rules every session follows are
in `CLAUDE.md`. **Read `CLAUDE.md` once, all the way through.** It's short.

---

## 1. Before your first day (the Owner does this)

- [ ] Invites your GitHub account to the organization, with **Write** access
      to this repository
- [ ] Gives you a Claude account or seat
- [ ] Adds you to the Teams channel where GitHub posts updates
- [ ] Assigns you a first ticket

## 2. Accounts

1. **Accept the organization invite** (email from GitHub, or github.com → your
   profile picture → Your organizations).
2. **Turn on two-step sign-in** on GitHub if it isn't on: Settings → Password
   and authentication.
3. **Phone alerts:** install **GitHub Mobile** on your phone. On github.com:
   Settings → Notifications → "Participating, @mentions and custom" to email
   and GitHub Mobile.

## 3. Install the tools (one script)

1. On github.com, open this repository → **Code** → **Download ZIP**. Unzip it.
2. In PowerShell, run the setup script from the unzipped folder:
   ```powershell
   & "<unzipped folder>\scripts\setup-dev-machine.cmd"
   ```
   It installs Git, .NET, Visual Studio Code, the GitHub CLI, Node.js, Python and
   Claude Code (skipping any already there), asks your name and email for Git, and signs
   the GitHub command line in (a browser page opens; paste the code it shows).
3. Open a new PowerShell window, type `claude`, sign in with the account you
   were given, then `/exit`.
4. Delete the unzipped folder. You'll get the real copy in the next step.

**Check:** run the script again with `-CheckOnly` at the end. Every line says OK.

## 4. Get the code and run it

```powershell
cd $HOME
gh repo clone huteleven/hello-world
cd hello-world
dotnet test
dotnet run --project src/HelloWorld --launch-profile http
```
Open the `http://localhost` address it prints (it's the same every time). Ctrl+C stops it.

**Check:** the tests pass, and the app opens in your browser.

## 5. Your first fix

The Owner has assigned you a small ticket that is `ready`.

1. **Read the ticket** and every comment on it.
2. **Start a Coder session** in the repository folder: type `claude`, then:
   ```
   You are the Coder. Read roles/CODER.md and CLAUDE.md, then work on ticket #<number>.
   ```
3. **Watch it work.** It makes a branch, writes the change and a test, runs the
   tests, runs the Simplifier, and opens a pull request. Answer its questions;
   if it asks about a business rule, that question goes to the Owner on the
   ticket, not to you.
4. **Look at the result yourself:** read the pull request, and for a screen
   change, run the app (`gh pr checkout <number>`, then run it) and click
   through it.
5. **Wait for CI** (✅ on the pull request) and the **Reviewer.** If it comes
   back `changes-requested`, start a new Coder session with the same message:
   it picks up the Reviewer's list.
6. **The Owner merges.** Then the Tester tries it.

**Check:** your pull request is merged and your ticket is `testing` or later.
That's it: you're contributing.

---

## Rules you must keep

- **Never push to `main` or merge.** GitHub blocks it anyway; the Owner merges.
- **One ticket, one branch, one session.**
- **Found something else? Log it, don't fix it.** A new ticket from the Bug or
  Cleanup template, a one-line link on your ticket, then carry on.
- **Never guess a business rule.** Ask on the ticket, add `needs-owner`.
- **No passwords, keys, tokens or real customer data** in code, tickets,
  screenshots or chat with an AI.
- **Don't change `.github/`, CI or repository settings.**
- **Never weaken a test** to get a ✅.

## Your everyday work

| You'll be asked to | How |
|---|---|
| Run a Coder on a ticket | Step 5 above |
| Review a design (if you're the design reviewer) | Read the design on the `design-review` ticket. Approve: comment, remove `design-review`, add `needs-owner`. Changes: comment what to change, remove `design-review`, add `needs-design` |
| Click through a `human-testing` pull request | `gh pr checkout <number>`, run the app, follow the steps in the @mention, then set `approved` or `changes-requested` with what you saw |
| Log a problem | Issues → New issue → **Bug** or **Cleanup** |
| Ask for something new | Issues → New issue → **Request** |
| Answer an agent's question | Reply on the ticket; the Owner adds `ready` again |

## Where things are

| | |
|---|---|
| `CLAUDE.md` | Rules, build/test/run, how we write code |
| `roles/` | Each AI role's job |
| `docs/DESIGN-STANDARDS.md` | How screens look and read |
| `docs/agent-guidance/` | Tickets, coding standards, testing, reuse rules, shared components, business processes |
| `docs/RELEASING.md` | How a release happens (Owner only) |
| `.github/` | CI and templates (Owner only) |

**Stuck?** Ask in the Teams channel, or @mention the Owner on your ticket.
