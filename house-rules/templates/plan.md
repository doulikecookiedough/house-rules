# Plan

A plan shapes what to build and why, before any issue exists. It stays a proposal until the human approves it, and then `write-issue` records it.

## Where it goes

- **While it is being reviewed,** the plan lives in the conversation.
- **Once approved,** `write-issue` records it straight away, as in [From a plan](issue.md#from-a-plan):
  - **one slice:** the plan becomes that issue
  - **several slices:** a parent issue holds the plan, and each slice becomes its own issue, linked to the parent

## Template

```markdown
## Plan · <goal in a few words>

### Description
What exists today and why it needs to change, with links.

What changes: the shape of the solution, in a few sentences, then a list of its parts or steps if it has several.

### Done when
- [ ] an observable outcome someone can check

### Slices
| # | Slice | Zone | Why this zone | Depends on |
|---|---|---|---|---|
| 1 | … | … | … | — |

### Decisions needed
- **A short name:** the question, with a recommendation

### Diagram
When the work involves a flow, a lifecycle, a race or a structure.
```

- **The heading states the goal,** and the description and anything left out follow the [issue template](issue.md#template): usually two short paragraphs, a list where the change has several parts or steps, and a leave-out only where a reader would expect one.
- **The text follows [Writing](../standards/writing.md).** A plan has no zone of its own, so the slices table, where each slice's zone shows, comes straight after "Done when".
- **Nothing to report reads "None."** under a heading. The Diagram section is left out when nothing calls for one.
- **"Done when" lists outcomes, not activities.** Write "a reviewer can see the uploaded logo on the settings page", not "work on the logo".
- **Small work is a plan with one slice.**
- **A plan carries no time estimates.** Small slices make size obvious.

## Example

````markdown
## Plan · Credit notes on invoices

### Description
Refunds are corrected by hand today, so invoice totals and the ledger disagree. Invoices have line items and a total, and an issued invoice can't be reduced.

This plan lets staff issue a credit note against one invoice, and shows it on the invoice page with the reduced balance. Refunds to a card, and one credit note covering several invoices, are separate features.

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
