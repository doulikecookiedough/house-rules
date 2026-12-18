# Writing

These standards apply to the records written as work goes on: issues, plans, reviews, pull requests and handbacks, whether a person or an agent writes them.

A record is read far more often than it is written, and mostly scanned. A reader decides within seconds whether to read on, so what matters goes where the eye lands first.

## Layout

- **A record tells a story.** Its paragraphs take a reader from what exists, to why it needs to change, to what changes, each following from the one before. It has as many paragraphs as the story needs.
- **The first sentence of a paragraph says what it is about,** so a reader can skim the openings and still follow.
- **One list, one kind.** A list holds one kind of thing, such as the pieces of work in an issue or the changes in a pull request's summary. A story told as a list, or a list that mixes descriptions with tasks, leaves the reader to work out how the items connect.
- **A settled choice is part of the story,** stated as how the thing works, with its reason. A question still open becomes a task, or is settled before the record is written.
- **Related work is linked in the sentence it relates to,** including any issue that covers something left out.
- **Facts an agent or a filter needs go on one line at the top,** such as an issue's zone.
- **Headings mark parts a reader jumps between,** such as a pull request's Summary and What this does. A short record needs none, and one that fits on one screen leads its parts with bold labels, as a handback does.

*Known as: front-loading. Readers scan the top of a page and the start of each line, in what the Nielsen Norman Group calls the [F-shaped pattern](https://www.nngroup.com/articles/f-shaped-pattern-reading-web-content/), so the first sentence of each paragraph carries its point.*

## Lists

- **Reasoning goes in sentences.** A list suits parallel items that stand alone. An explanation needs its "so" and "because", which a list of fragments drops.
- **One idea per bullet.** A bullet that holds two ideas becomes two bullets.
- **Steps done in order are numbered.** A numbered list says the order matters, and a bulleted list says it doesn't.
- **About 30 words at most.** A longer bullet is split, or its detail moves into sub-bullets.
- **No chains.** A semicolon inside a bullet usually joins two bullets.
- **A bold label leads each item** only where a reader scans the list for one item, such as a plan's questions or a review's findings.

## Punctuation and names

- **Explanations end with a full stop:** paragraphs, "None." under a heading, and bullets that give a reason or a judgement, such as a review finding or a plan's question.
- **Entries take none:** fact lines, checkboxes, a pull request's Summary, numbered steps, and the items of a log, such as a handback's Done and Decided lists or a review's Checked list. They work like the rows of a table.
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

After, the same issue is the [issue template's example](../templates/issue.md#example): a story in a few paragraphs, then one checklist of the work.
