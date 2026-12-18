# Issue

An issue is the brief that work is built from. Agents are stateless, so the issue carries everything the work needs: what to build, why, what done means, and every decision already made. It is a record, so it is precise and impersonal and carries no meta-commentary.

## Title

A short description in the imperative, in the same voice as a commit description: "Add credit notes to invoices". The title carries no prefix, type or zone; the zone is a label.

## Template

```markdown
**Zone:** green, yellow or red · why
**Depends on:** the issues that must merge first · **Part of:** the parent issue

### Description
What exists today and why it needs to change, with links. For a bug: the numbered steps to reproduce it, what happens, and what should happen.

What changes: the shape of the solution, in a few sentences, then a list of its parts or steps if it has several.

### Done when
- [ ] an observable outcome someone can check

### Decisions
- **A short name:** each decision already made, with its answer

### Diagram
When the work involves a flow, a lifecycle, a race or a structure.
```

- **The title states the goal,** so the body doesn't repeat it.
- **The description is usually two short paragraphs:** first what exists and why it needs to change, then what changes. It runs longer when an issue needs more context. Sentences carry the reasoning, the "so" and the "because", that a list of fragments loses.
- **A change with several parts or steps lists them** after the sentences that explain it, numbered when the order matters. Each part stays in the issue, so the builder doesn't have to infer it.
- **Say what's left out only when a reader would expect it:** in the description, linking the issue that covers it, or as a decision when leaving it out was a choice worth a reason.
- **The text follows [Writing](../standards/writing.md):** the facts first, then the sections in the order a reader needs them.
- **Nothing to report reads "none"** on a fact line, and "None." under a heading. Part of is left out when there is no parent, and the Diagram section when nothing calls for one.
- **"Done when" lists outcomes, not activities,** as in a plan. *Known as: acceptance criteria.*
- **An open decision** is marked "Open", with a recommendation. Until it is settled, the issue isn't ready to build.

## From a plan

An approved plan becomes issues word for word, apart from these changes:

- **The title replaces the plan's heading.**
- **Decisions needed becomes Decisions,** and each decision records its answer.
- **One slice:** the slice's row becomes the fact lines, with its zone on the Zone line and its dependencies on the Depends on line. The Slices table goes.
- **Several slices:** the plan becomes a parent issue, and its slice table gains an Issue column linking each slice to its own issue. The parent carries no zone label: it is never built, and its table shows each slice's zone.

## Ready to build

An issue is ready to build when:

- [ ] the description says what exists, why it needs to change, and what changes;
- [ ] "Done when" lists outcomes someone can check;
- [ ] the zone label is set, its reason is in the body, and the human has confirmed it;
- [ ] no decision about the product, the domain, legal matters, money or security is open;
- [ ] everything it depends on has merged.

**Delegated work starts only from a ready issue.** Paired work can start sooner: open decisions are settled together, and each one is recorded in the issue as soon as it is settled.

*Known as: a [Definition of Ready](https://agilealliance.org/glossary/definition-of-ready/).*

## Changing an issue

- **The body is the current truth.** When the scope, a decision or the zone changes, the body is edited to match, so it can always be read on its own.
- **Nothing is dropped unnoticed.** Before a body is replaced, the new one is compared with the old one item by item, and anything left out is named, with its reason, for the human to confirm.
- **No comment records the change.** The commits and the pull request tell how the work got there, and trackers such as GitHub also keep the body's earlier versions. A comment would repeat them and give a reader more to scan.
- **A zone change** also follows [Changing a zone](../rules/risk.md#changing-a-zone).

*Known as: a [single source of truth](https://en.wikipedia.org/wiki/Single_source_of_truth). The current state lives in one place, and nothing else repeats it.*

## Example

The [credit-note plan](plan.md#example) had three slices. Once it was approved, it became a parent issue, #20, holding the plan with an Issue column linking #21, #22 and #23. The first slice became this issue, shown with its title and label above the body:

```markdown
Title: Add the credit note record, switched off
Label: zone: yellow

**Zone:** yellow · a new data model, not yet used
**Depends on:** none · **Part of:** #20

### Description
Refunds are corrected by hand today, so invoice totals and the ledger disagree. Invoices have line items and a total, but nothing records a reduction to an issued invoice.

This slice adds a credit note record, holding an amount and a reason against an invoice, with its validations. A switch keeps credit notes off, so nothing staff see changes until the later slices use it. Showing credit notes (#22) and issuing them (#23) are separate slices.

### Done when
- [ ] a credit note with an amount and a reason can be saved against an invoice
- [ ] a credit note that would take the invoice balance below zero is rejected
- [ ] with the switch off, nothing staff see has changed

### Decisions
- **Negative balances:** a credit note can't take the invoice balance below zero. Overpayments are a separate feature.
```
