# Business processes

How the business's main processes work in this app: for example payments,
orders and fulfillment. These are the rules a technical change must not
quietly break.

**Read a guide when** your ticket touches that process. Read only that one.

## The list

| Process | Guide | Owner of the rules |
|---|---|---|
| *(none yet: hello-world has no business processes)* | | |

A real project adds one guide per process, for example `PAYMENTS.md`,
`ORDERS.md`, `FULFILLMENT.md`, using `PROCESS-TEMPLATE.md`.

## Rules for every process
- **The Owner (or the named business owner) decides the rules.** Code follows
  them. An AI never changes a business rule on its own judgment.
- **A technical fix keeps the business behavior.** If a change would alter who
  is charged, shipped, notified or blocked, or when, say so plainly on the
  ticket and get the Owner's decision first.
- **Never resend an outside action whose result is unknown** (a payment, a
  shipment, an order to a supplier). Check its status first.
- **When something happens, that action starts the next step.** Don't rely on
  a timer that scans for changes later.
- **Keep a history of important changes:** who changed it, when, the value
  before and the value after.
