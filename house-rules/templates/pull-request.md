# Pull request

A pull request is the permanent record of why a change exists and how it solves the problem. Commit messages are one line, so this is where the why lives. The test: someone a year from now, with only this pull request and its issue, can explain why the change was needed and why it is built this way.

It is a record, so it is precise and impersonal and carries no meta-commentary.

## Title

`<Topic>-<issue number>: <Title>`, matching the branch's topic and the issue: `Feature-31: Add invoice PDF downloads`. The topics are the branch topics: Feature, Fix and Chore. Work without an issue drops the number: `Chore: Update the test framework`.

## Template

```markdown
## Summary
- What changes, in the imperative, like a commit line

## What this does
Why this was needed and how it is built, one paragraph for each part of the change. Each paragraph says what changed and why it works this way, including the options not taken, and links the issues that cover related work.

## After deploy
Anything someone must do once it ships, and how to check that it worked.

Closes #<issue>.
```

- **The text follows [Writing](../standards/writing.md).** The Summary can be read in ten seconds, and What this does tells the full story below it. *Known as: the inverted pyramid, as in the [profile](../profiles/default.md#communication).*
- **What this does is told from the reader's side:** the problem and the change as someone who wasn't there would meet them. How each piece is built, and the edge cases a review found, get a sentence at most, because the commits and the changed files hold the breakdown. *Known as: the [curse of knowledge](https://en.wikipedia.org/wiki/Curse_of_knowledge). Once you know the details, it's hard to imagine not knowing them, so every one seems worth saying.*
- **The Summary has at most five bullets,** each a change in the imperative, like a commit line.
- **What this does names the options not taken.** Without them, the choice looks arbitrary, and someone eventually changes it back to the option already rejected.
- **A P1 found in review, a departure from the approved plan, a commit over five files or a new commit area** gets a sentence where it matters, with its reason. The rest of the review stays in the review.
- **What was seen working, where a test can't show it,** gets a sentence too, such as a page checked in the running app.
- **A diagram is added** when the change involves a flow, a lifecycle, a race or a structure, placed and framed as the [diagram standards](../standards/diagrams.md) describe. GitHub draws Mermaid diagrams in pull requests.
- **After deploy is left out** when nothing needs doing.
- **`Closes #<issue>.` ends the body,** after what a reader checks first, and stays plain text so GitHub closes the issue when the pull request merges. Work without an issue, such as an adoption, has no `Closes` line.

## Example

````markdown
Feature-31: Add invoice PDF downloads

## Summary
- Add a Download PDF button to each issued invoice's page
- Build the PDF from the stored invoice at each download
- Refuse downloads of cancelled invoices and of other customers' invoices

## What this does
Customers asked support for copies of their invoices, which staff exported by hand. Each issued invoice's page now has a Download PDF button, open only to the customer the invoice belongs to. A cancelled invoice can't be downloaded, because it no longer stands as a bill.

The existing invoice renderer builds the PDF from the stored invoice each time it is downloaded, so it always matches what was billed. Storing a generated PDF was considered and rejected: every stored copy would need regenerating whenever the invoice layout changed. A download is checked before anything is rendered:

```mermaid
flowchart LR
    click["Download clicked"] --> check{"Issued, and the customer's own?"}
    check -- yes --> render["Rendered from the stored invoice"] --> sent["PDF sent"]
    check -- no --> refused["Refused"]
```

Nothing is rendered for a request that fails the check. The invoice list still loads every invoice at once, which is #34.

Closes #31.
````
