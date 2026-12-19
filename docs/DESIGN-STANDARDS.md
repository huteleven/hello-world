# Design standards

How every screen looks and reads, so the whole app feels like one product.
The Designer designs from this file; the Coder builds to it; the Reviewer and
Tester check against it.

**Changing this file is the Owner's decision.** The Designer proposes a change
on a ticket; the Owner approves it; then it's updated here.

The app uses **Bootstrap 5**, which comes with the Blazor template. Use its
classes as listed below. Don't add another style library or one-off styles.

---

## Brand

| | |
|---|---|
| **Product name** | Hello World (written exactly like this) |
| **Logo** | None yet. Show the product name as text in the top bar. |
| **Font** | Bootstrap's default system font. No other fonts. |
| **Main color** (buttons, links) | Bootstrap blue `#0d6efd` (`primary`) |
| **Success** | Green `#198754` (`success`) |
| **Warning** | Amber `#ffc107` (`warning`) |
| **Error** | Red `#dc3545` (`danger`) |
| **Text** | Near-black `#212529`; quieter text `#6c757d` (`text-secondary`) |
| **Background** | White |

Never show meaning by color alone: always add a word or an icon too.

## Tone of voice

- **Plain and friendly, not chatty.** Write like a helpful person at a desk.
- **Short sentences, everyday words.** No technical terms, codes or internal names.
- **Speak to the person:** "Your greeting is saved", not "Greeting saved successfully".
- **No blame.** "That email address is missing an @", not "Invalid input".
- **Sentence case** for headings and buttons: "Save greeting", not "Save Greeting".

## Wording rules

- **Every message says what happened and what to do next.**
  "We couldn't save your greeting. Check your connection and try again."
- **Buttons are verbs that say what they do:** "Save greeting", "Delete
  customer". Never "OK", "Submit" or "Yes" on their own.
- **Dates:** `December 19, 2026`. With time: `December 19, 2026 at 2:30 PM`.
- **Money:** `$1,234.50`. **Numbers:** `1,234`.
- **Names of things** are written the same everywhere, as the ticket's wording table says.

---

## Patterns

### Page
- One **`<h1>` page title** at the top that says what the page is ("Customers").
- Optional one-line description under it in `text-secondary`.
- **One main action per page** as a `btn btn-primary`, top right of the title
  row or at the end of a form.
- The browser tab title matches the page title: `<PageTitle>Customers</PageTitle>`.

### Buttons
| Kind | Class | Use |
|---|---|---|
| Main | `btn btn-primary` | The one thing the page is for. One per page or form. |
| Other | `btn btn-outline-secondary` | Cancel, Back, secondary actions |
| Dangerous | `btn btn-danger` | Delete or anything that can't be undone, always after a confirm |

- While a button is working, disable it and show "Saving…" so it can't be clicked twice.

### Forms
- **Label above each field** (`form-label`), field below (`form-control`).
- **Required fields** marked with "(required)" after the label. No asterisks.
- **Errors appear under the field they belong to**, in red, as a full
  sentence, after the person leaves the field or presses the main button.
- Buttons at the bottom, left-aligned: main action first, then Cancel.
- After saving: stay on the page and show a success message, or go to the
  saved record. Never leave the person unsure whether it saved.

### Tables (lists of records)
- Class `table table-hover`. Column headings in sentence case.
- The first column links to the record.
- A **search box** above the table. Search **ignores capital letters**
  ("ac" finds "Acme Corp").
- Numbers and money aligned right. Dates as in the wording rules.
- More than 25 rows: split into pages.

### Messages
| Kind | Class | Example |
|---|---|---|
| Success | `alert alert-success` | "Your greeting is saved." |
| Warning | `alert alert-warning` | "This customer has no email address, so we can't send the invoice." |
| Error | `alert alert-danger` | "We couldn't save your greeting. Try again in a minute." |

- Put the message at the top of the content, under the page title.
- Success messages can disappear after a few seconds; errors stay until the person acts.

### Empty pages
Never show a blank table or empty space. Say what would be here and how to add it:
"No customers yet. Add your first customer to get started." plus the main button.

### Loading
Show "Loading…" with a Bootstrap spinner (`spinner-border spinner-border-sm`)
where the content will appear. Never a blank page.

### Confirm before anything that can't be undone
A dialog that names the thing: "Delete customer Acme Corp? This can't be
undone." Buttons: "Delete customer" (`btn-danger`) and "Cancel".

### Narrow screens (phones)
- Everything still works at 375 pixels wide.
- Forms become one column. Buttons can go full width.
- Tables scroll sideways inside `table-responsive` rather than squashing.

### Accessibility
- Every field has a visible label.
- Everything works with the keyboard alone (Tab, Enter, Esc).
- Text is readable against its background. The colors above already are.
- Images that carry meaning have `alt` text.
