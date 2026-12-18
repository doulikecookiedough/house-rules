# Writing

These standards apply to the records written as work goes on: issues, plans, reviews, pull requests and handbacks, whether a person or an agent writes them.

A record is read far more often than it is written, and mostly scanned. A reader decides within seconds whether to read on, so what matters goes where the eye lands first.

## Layout

- **The facts come first.** Short lines at the top give what a reader checks before reading on, such as an issue's zone, what it depends on and its parent.
- **Sections are marked with headings:** `###`, or `##` and `###` where a record has two levels, as a pull request does. A bold label is the same size as the text around it, so a section marked with one disappears into the block.
- **A record that fits on one screen leads each part with a bold label instead,** as a handback does. Its parts are a line or two each, so headings would outweigh them, and on one screen nothing gets lost.
- **Sections run in the order a reader needs them:** what the work is for, then what done means, then the detail. Each template sets its own order.

*Known as: front-loading. Readers scan the top of a page and the start of each line, in what the Nielsen Norman Group calls the [F-shaped pattern](https://www.nngroup.com/articles/f-shaped-pattern-reading-web-content/).*

## Lists

- **Reasoning goes in sentences.** A list suits parallel items that stand alone. An explanation needs its "so" and "because", which a list of fragments drops.
- **One idea per bullet.** A bullet that holds two ideas becomes two bullets.
- **Steps done in order are numbered.** A numbered list says the order matters, and a bulleted list says it doesn't.
- **About 30 words at most.** A longer bullet is split, or its detail moves into sub-bullets.
- **No chains.** A semicolon inside a bullet usually joins two bullets.
- **A list that mixes kinds leads each item with a short bold label,** such as **Root files:** in a list of decisions.

## Punctuation and names

- **Explanations end with a full stop:** paragraphs, "None." under a heading, and bullets that give a reason or a judgement, such as a review finding or an issue's decision.
- **Entries take none:** fact lines, checkboxes, and the items of a log, such as a handback's Done and Decided lists or a review's Checked list. They work like the rows of a table.
- **A bullet of more than one sentence is an explanation.**
- **Names from the code go in backticks:** files, commands, branches, labels and skill names.

## Example

Before, as one dense block:

```markdown
**In scope:** the credit note record; its validations; a switch that keeps credit notes off.
**Out of scope:** showing credit notes (#22); issuing them (#23).
**Done when:** a credit note can be saved against an invoice; one that would take the balance below zero is rejected.
**Zone:** yellow. A new data model, not yet used.
```

After, with the facts first, headings, the reasoning in sentences, and one idea per bullet:

```markdown
**Zone:** yellow · a new data model, not yet used
**Depends on:** none · **Part of:** #20

### Description
This slice adds the credit note record and its validations, behind a switch that keeps credit notes off. Showing credit notes (#22) and issuing them (#23) are separate slices.

### Done when
- [ ] a credit note with an amount and a reason can be saved against an invoice
- [ ] a credit note that would take the invoice balance below zero is rejected
```
