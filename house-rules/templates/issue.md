# Issue

An issue is the brief that work is built from. Agents are stateless, so the issue carries what the builder can't work out alone: what to build, why, what done means, and the choices already settled. It is a record, so it is precise and impersonal and carries no meta-commentary.

## Title

A short description in the imperative, in the same voice as a commit description: "Add credit notes to invoices". The title carries no prefix, type or zone; the zone is a label, or on a tracker without labels, the Zone line alone.

## Template

```markdown
**Zone:** green, yellow or red · why

What exists today, and why it needs to change, with links. For a bug: the numbered steps to reproduce it, what happens, and what should happen.

What changes, told as the next part of the story: how it will behave, the choices already settled and their reasons, and the issues that cover the work around it.

- [ ] A piece of the work, concrete enough that someone can check it's done
```

- **The title states the goal,** so the body doesn't repeat it.
- **An issue holds the what and the why,** plus anything the builder can't safely decide alone, such as a rule that must hold or the order work must merge in. How it's built is settled while building, and recorded in the commits and the pull request. *Known as: [Card, Conversation, Confirmation](https://ronjeffries.com/xprog/articles/expcardconversationconfirmation/). The card stays small on purpose, and the detail comes out in the conversation.*
- **The description tells the story** in as many paragraphs as it needs, from what exists and why it needs to change to what changes. A reader can follow it from start to finish, because its sentences carry the "so" and the "because" that a list of points loses. Most issues need two or three paragraphs, and a larger one takes more.
- **A question still open becomes a task,** such as "Check which date format the bank's import expects", or is settled before the issue is ready to build. A settled one is part of the story, as [Writing](../standards/writing.md) describes.
- **Related issues are linked in the sentence they relate to:** the parent, anything that must merge first, and any issue that covers something a reader would expect to find here.
- **The checklist is the work:** one item for each piece, in the imperative like a commit line, with a result someone can check. "Work on the logo" can't be checked, while "Show the uploaded logo on the settings page" can. Nothing else goes in it.
- **A diagram is added** when the work involves a flow, a lifecycle, a race or a structure, placed and framed as the [diagram standards](../standards/diagrams.md) describe.
- **The text follows [Writing](../standards/writing.md).**

## From a plan

An approved plan becomes issues without losing anything it says:

- **The title replaces the plan's heading.**
- **The plan's description becomes the issue's,** and each answer to its Decisions needed joins the story, as part of how the thing behaves.
- **One slice:** its zone and reason go on the Zone line, anything it depends on is linked in the description, and the checklist holds the work that delivers the plan's Done when.
- **Several slices:** the plan becomes a parent issue, whose checklist lists each slice by its issue number and title. The parent carries no zone label, because it is never built. The plan's Done when is shared out among the slices, whose checklists hold the work that delivers it.

## Ready to build

An issue is ready to build when:

- [ ] the description tells what exists, why it needs to change, and what changes
- [ ] the checklist holds the pieces of the work, each concrete enough to check
- [ ] the zone is set as a label, or on a tracker without labels on the Zone line alone, with its reason on the Zone line, and the human has confirmed it
- [ ] no question about the product, the domain, legal matters, money or security is open
- [ ] everything it depends on has merged

**Delegated work starts only from a ready issue.** Paired work can start sooner: open questions are settled together, and each answer goes into the description as soon as it is settled.

*Known as: a [Definition of Ready](https://agilealliance.org/glossary/definition-of-ready/).*

## Changing an issue

- **The body is the current truth.** When the work, a decision or the zone changes, the body is edited to match, so it can always be read on its own.
- **Nothing is dropped unnoticed.** Before a body is replaced, the new one is compared with the old one item by item, and anything left out is named, with its reason, for the human to confirm.
- **No comment records the change.** The commits and the pull request tell how the work got there, and trackers such as GitHub also keep the body's earlier versions. A comment would repeat them and give a reader more to scan.
- **A zone change** also follows [Changing a zone](../rules/risk.md#changing-a-zone).

*Known as: a [single source of truth](https://en.wikipedia.org/wiki/Single_source_of_truth). The current state lives in one place, and nothing else repeats it.*

## Example

The first slice of the [credit-note plan](plan.md#example), part of the parent issue #20, became this issue, shown with its title and label above the body:

```markdown
Title: Add the credit note record, switched off
Label: zone: yellow

**Zone:** yellow · a new data model, not yet used

Refunds are corrected by hand today, so invoice totals and the ledger disagree. Invoices have line items and a total, but nothing records a reduction to an issued invoice.

This slice adds a credit note record that holds an amount and a reason against one invoice. A credit note can't take the invoice's balance below zero, because overpayments are a separate feature with their own rules. A switch keeps credit notes off, so nothing staff see changes until the later slices use them: showing credit notes is #22, and issuing them is #23. Part of #20.

- [ ] Add a credit note record with an amount and a reason, saved against an invoice
- [ ] Reject a credit note that would take the invoice balance below zero
- [ ] Keep credit notes behind a switch that's off, so nothing staff see changes
```
