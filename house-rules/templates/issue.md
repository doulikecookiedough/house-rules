# Issue

An issue is the brief that work is built from. Agents are stateless, so the issue carries everything the work needs: what to build, why, what done means, and every decision already made. It is a record, so it is precise and impersonal and carries no meta-commentary.

## Title

A short description in the imperative, in the same voice as a commit description: "Add credit notes to invoices". The title carries no prefix, type or zone; the zone is a label.

## Template

```markdown
**Zone:** green, yellow or red · why
**Depends on:** the issues that must merge first · **Part of:** the parent issue

### Goal
One sentence.

### Why
The problem, and who it is for.

### Done when
- [ ] an observable outcome someone can check

### Scope
**In**
- what this issue changes

**Out**
- what it leaves alone, linking the issues that cover it

### What exists
Today's behaviour, with links. For a bug: the steps to reproduce it, what happens, and what should happen.

### Decisions
- **A short name:** each decision already made, with its answer

### Diagram
When the work involves a flow, a lifecycle, a race or a structure.
```

- **The text follows [Writing](../standards/writing.md):** the facts first, then the sections in the order a reader needs them.
- **Nothing to report reads "none"** on a fact line, and "None." under a heading. Part of is left out when there is no parent, and the Diagram section when nothing calls for one.
- **"Done when" lists outcomes, not activities,** as in a plan. *Known as: acceptance criteria.*
- **An open decision** is marked "Open", with a recommendation. Until it is settled, the issue isn't ready to build.

## A parent issue

When a plan has several slices, a parent issue holds the approved plan word for word, with two changes:

- **the title replaces the plan's heading;**
- **the slice table gains an Issue column,** linking each slice to its own issue.

Each decision also records its answer, as in any issue. The parent carries no zone label: it is never built, and its table shows each slice's zone.

## Ready to build

An issue is ready to build when:

- [ ] the goal and why are stated;
- [ ] in scope and out of scope are both stated;
- [ ] "Done when" lists outcomes someone can check;
- [ ] the zone label is set, its reason is in the body, and the human has confirmed it;
- [ ] no decision about the product, the domain, legal matters, money or security is open;
- [ ] everything it depends on has merged.

**Delegated work starts only from a ready issue.** Paired work can start sooner: open decisions are settled together, and each one is recorded in the issue as soon as it is settled.

*Known as: a [Definition of Ready](https://agilealliance.org/glossary/definition-of-ready/).*

## Changing an issue

- **The body is the current truth.** When the scope, a decision or the zone changes, the body is edited to match, so it can always be read on its own.
- **A comment records each change:** the date, what changed and why. A zone change also follows [Changing a zone](../rules/risk.md#changing-a-zone).

*Known as: an [audit trail](https://en.wikipedia.org/wiki/Audit_trail). The current state lives in one place, and the history of how it got there sits beside it.*

## Example

The [credit-note plan](plan.md#example) had three slices. Once it was approved, it became a parent issue, #20, holding the plan with an Issue column linking #21, #22 and #23. The first slice became this issue, shown with its title and label above the body:

```markdown
Title: Add the credit note record, switched off
Label: zone: yellow

**Zone:** yellow · a new data model, not yet used
**Depends on:** none · **Part of:** #20

### Goal
Credit notes can be stored against an invoice, ready for the later slices to use.

### Why
Refunds are corrected by hand today, so invoice totals and the ledger disagree. This slice adds the record the fix needs, with no visible change.

### Done when
- [ ] a credit note with an amount and a reason can be saved against an invoice
- [ ] a credit note that would take the invoice balance below zero is rejected
- [ ] with the switch off, nothing staff see has changed

### Scope
**In**
- the credit note record and its validations
- a switch that keeps credit notes off

**Out**
- showing credit notes (#22)
- issuing them (#23)

### What exists
Invoices have line items and a total. Nothing records a reduction to an issued invoice.

### Decisions
- **Negative balances:** a credit note can't take the invoice balance below zero. Overpayments are a separate feature.
```
