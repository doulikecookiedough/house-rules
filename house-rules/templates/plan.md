# Plan

A plan shapes what to build and why, before any issue exists. It stays a proposal until the human approves it, and then `write-issue` records it.

## Where it goes

- **While it is being reviewed,** the plan lives in the conversation.
- **Once approved,** `write-issue` records it straight away:
  - **one slice:** the plan becomes that issue;
  - **several slices:** a parent issue holds the plan, and each slice becomes its own issue, linked to the parent.

## Template

```markdown
## Plan · <goal in a few words>

### Goal
One sentence.

### Why
The problem, and who it is for.

### Done when
- [ ] an observable outcome someone can check

### Slices
| # | Slice | Zone | Why this zone | Depends on |
|---|---|---|---|---|
| 1 | … | … | … | — |

### Scope
**In**
- what the plan changes

**Out**
- what it leaves alone

### What exists
Today's behaviour, with links.

### Decisions needed
- **A short name:** the question, with a recommendation

### Diagram
When the work involves a flow, a lifecycle, a race or a structure.
```

- **The text follows [Writing](../standards/writing.md).** A plan has no zone of its own, so the slices table, where each slice's zone shows, comes straight after "Done when".
- **Nothing to report reads "None."** under a heading. The Diagram section is left out when nothing calls for one.
- **"Done when" lists outcomes, not activities.** Write "a reviewer can see the uploaded logo on the settings page", not "work on the logo".
- **Small work is a plan with one slice.**
- **A plan carries no time estimates.** Small slices make size obvious.

## Example

````markdown
## Plan · Credit notes on invoices

### Goal
Staff can issue a credit note against an invoice.

### Why
Refunds are corrected by hand today, so invoice totals and the ledger disagree.

### Done when
- [ ] staff can issue a credit note for part or all of an invoice
- [ ] the invoice page shows each credit note and the reduced balance
- [ ] an issued credit note can't be edited

### Slices
| # | Slice | Zone | Why this zone | Depends on |
|---|---|---|---|---|
| 1 | Credit note record and its validations, switched off | Yellow | New data model, not yet used | — |
| 2 | Credit notes shown on the invoice page | Yellow | Changes a page staff rely on | 1 |
| 3 | Issuing credit notes switched on | Red | Changes the balance of a financial record | 1, 2 |

### Scope
**In**
- a credit note against one invoice
- showing it on the invoice page

**Out**
- refunds to a card
- one credit note covering several invoices

### What exists
Invoices have line items and a total. An issued invoice can't be reduced.

### Decisions needed
- **Negative balances:** can a credit note exceed the invoice total? Recommend no: the balance never goes below zero, and overpayments are a separate feature.

### Diagram

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Draft
    Draft --> Issued: staff issue it
    Issued --> [*]
```
````

Slices 1 and 2 build the feature while it is switched off, so only the small slice 3 is red. That is [split before you override](../rules/risk.md#split-before-you-override) in practice.
