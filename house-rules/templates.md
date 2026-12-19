# Templates

The shape of each record agents write.

## Issue

An issue is the brief that work is built from. Agents are stateless, so the issue carries what the builder can't work out alone: what to build, why, what done means, and the choices already settled. It is a record, so it is precise and impersonal and carries no meta-commentary.

### Title

A short description in the imperative, in the same voice as a commit description: "Add credit notes to invoices". The title carries no prefix, type or zone; the zone is a label, or on a tracker without labels, the Zone line alone.

### Template

```markdown
**Zone:** green, yellow or red · why

What exists today, and why it needs to change, with links. For a bug: the numbered steps to reproduce it, what happens, and what should happen.

What changes, told as the next part of the story: how it will behave, the choices already settled and their reasons, and the issues that cover the work around it.

- [ ] A piece of the work, concrete enough that someone can check it's done
```

- **The title states the goal,** so the body doesn't repeat it.
- **An issue holds the what and the why,** plus anything the builder can't safely decide alone, such as a rule that must hold or the order work must merge in. How it's built is settled while building, and recorded in the commits and the pull request. *Known as: [Card, Conversation, Confirmation](https://ronjeffries.com/xprog/articles/expcardconversationconfirmation/). The card stays small on purpose, and the detail comes out in the conversation.*
- **The description tells the story** in as many paragraphs as it needs, from what exists and why it needs to change to what changes. A reader can follow it from start to finish, because its sentences carry the "so" and the "because" that a list of points loses. Most issues need two or three paragraphs, and a larger one takes more.
- **A question still open becomes a task,** such as "Check which date format the bank's import expects", or is settled before the issue is ready to build. A settled one is part of the story, as [Writing](standards.md#writing) describes.
- **Related issues are linked in the sentence they relate to:** the parent, anything that must merge first, and any issue that covers something a reader would expect to find here.
- **The checklist is the work:** one item for each piece, in the imperative like a commit line, with a result someone can check. "Work on the logo" can't be checked, while "Show the uploaded logo on the settings page" can. Nothing else goes in it.
- **A diagram is added** when the work involves a flow, a lifecycle, a race or a structure, placed and framed as the [diagram standards](standards.md#diagrams) describe.
- **The text follows [Writing](standards.md#writing).**

### From a plan

An approved plan becomes issues without losing anything it says:

- **The title replaces the plan's heading.**
- **The plan's description becomes the issue's,** and each answer to its Decisions needed joins the story, as part of how the thing behaves.
- **One slice:** its zone and reason go on the Zone line, anything it depends on is linked in the description, and the checklist holds the work that delivers the plan's Done when.
- **Several slices:** the plan becomes a parent issue, whose checklist lists each slice by its issue number and title. The parent carries no zone label, because it is never built. The plan's Done when is shared out among the slices, whose checklists hold the work that delivers it.

### Ready to build

An issue is ready to build when:

- [ ] the description tells what exists, why it needs to change, and what changes
- [ ] the checklist holds the pieces of the work, each concrete enough to check
- [ ] the zone is set (a label, or on a tracker without labels, the Zone line alone), its reason is on the Zone line, and the human has confirmed it
- [ ] no question about the product, the domain, legal matters, money or security is open
- [ ] everything it depends on has merged

**Delegated work starts only from a ready issue.** Paired work can start sooner: open questions are settled together, and each answer goes into the description as soon as it is settled.

*Known as: a [Definition of Ready](https://agilealliance.org/glossary/definition-of-ready/).*

### Changing an issue

- **The body is the current truth.** When the work, a decision or the zone changes, the body is edited to match, so it can always be read on its own.
- **Nothing is dropped unnoticed.** Before a body is replaced, the new one is compared with the old one item by item, and anything left out is named, with its reason, for the human to confirm.
- **No comment records the change.** The commits and the pull request tell how the work got there, and trackers such as GitHub also keep the body's earlier versions. A comment would repeat them and give a reader more to scan.
- **A zone change** also follows [Changing a zone](rules.md#changing-a-zone).

*Known as: a [single source of truth](https://en.wikipedia.org/wiki/Single_source_of_truth). The current state lives in one place, and nothing else repeats it.*

### Example

The first slice of the [credit-note plan](#example-1), part of the parent issue #20, became this issue, shown with its title and label above the body:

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

## Plan

A plan shapes what to build and why, before any issue exists. It stays a proposal until the human approves it, and then `write-issue` records it.

### Where it goes

- **While it is being reviewed,** the plan lives in the conversation.
- **Once approved,** `write-issue` records it straight away, as in [From a plan](#from-a-plan):
  - **one slice:** the plan becomes that issue
  - **several slices:** each slice becomes its own issue, and a parent issue lists them in its checklist

### Template

```markdown
## Plan · <goal in a few words>

### Description
What exists today and why it needs to change, with links.

What changes, told as the next part of the story.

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

- **The heading states the goal,** and the description tells the story as the [issue template](#template) describes.
- **The text follows [Writing](standards.md#writing).** A plan has no zone of its own, so the slices table, where each slice's zone shows, comes straight after "Done when".
- **Nothing to report reads "None."** under a heading. The Diagram section is left out when nothing calls for one.
- **"Done when" lists outcomes, not activities.** Write "a reviewer can see the uploaded logo on the settings page", not "work on the logo". An issue's checklist then holds the work that delivers it, such as "Show the uploaded logo on the settings page".
- **Small work is a plan with one slice.**
- **A plan carries no time estimates.** Small slices make size obvious.

### Example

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
A credit note's life, from draft to issued:

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Draft
    Draft --> Issued: staff issue it
    Issued --> [*]
```

Issuing is one way, so an issued credit note can't be edited.
````

Slices 1 and 2 build the feature while it is switched off, so only the small slice 3 is red. That is [split before you override](rules.md#split-before-you-override) in practice.

## Pull request

A pull request is the permanent record of why a change exists and how it solves the problem. Commit messages are one line, so this is where the why lives. The test: someone a year from now, with only this pull request and its issue, can explain why the change was needed and why it is built this way.

It is a record, so it is precise and impersonal and carries no meta-commentary.

### Title

`<Topic>-<issue number>: <Title>`, matching the branch's topic and the issue: `Feature-31: Add invoice PDF downloads`. The topics are the branch topics: Feature, Fix and Chore. Work without an issue drops the number: `Chore: Update the test framework`.

### Template

```markdown
## Summary
- What changes, in the imperative, like a commit line

## What this does
Why this was needed, and what changes, as a reader who wasn't there would meet it. Then why it's built this way, including the options not taken, with related issues linked where they matter.

## After deploy
Anything someone must do once it ships, and how to check that it worked.

Closes #<issue>.
```

- **The text follows [Writing](standards.md#writing).** The Summary can be read in ten seconds, and What this does tells the full story below it. *Known as: the inverted pyramid, as in the [profile](profiles/default.md#communication).*
- **What this does is told from the reader's side:** the problem and the change as someone who wasn't there would meet them. *Known as: the [curse of knowledge](https://en.wikipedia.org/wiki/Curse_of_knowledge). Once you know the details, it's hard to imagine not knowing them, so every one seems worth saying.*
- **How each piece is built gets a sentence at most,** because the commits and the changed files hold the breakdown.
- **The Summary has at most five bullets,** each a change in the imperative, like a commit line.
- **What this does names the options not taken.** Without them, the choice looks arbitrary, and someone eventually changes it back to the option already rejected.
- **A P1 found in review, a departure from the approved plan, a commit over five files or a new commit area** gets a sentence where it matters, with its reason. The rest of the review stays in the review.
- **What was seen working, where a test can't show it,** gets a sentence too, such as a page checked in the running app.
- **A diagram is added** when the change involves a flow, a lifecycle, a race or a structure, placed and framed as the [diagram standards](standards.md#diagrams) describe. GitHub draws Mermaid diagrams in pull requests.
- **After deploy is left out** when nothing needs doing.
- **`Closes #<issue>.` ends the body,** after what a reader checks first, and stays plain text so GitHub closes the issue when the pull request merges. Work without an issue, such as an adoption, has no `Closes` line.

### Example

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

## Review

A review is an independent check of a change against its issue and the house rules, written for the builder to act on. It is a record, so it is precise and impersonal and carries no meta-commentary.

### Where it goes

- **A branch before its pull request:** the conversation. `open-pr` carries only a P1 into the pull request body, and a handback carries the review if the session ends first.
- **An open pull request:** review comments on it, posted only after the human's yes.

### Template

```markdown
## Review · <branch or pull request> · round <n>

**Verdict:** ready for a pull request, fix and re-review, or a P1 for the human to decide on

### Overall
The change read as a whole: whether the approach fits the problem and the codebase, and anything missing.

### Findings
- **issue (P1):** what is wrong, at `path/to/file:42`
  - Why it matters, and the principle behind it, in as many sub-bullets as it needs.
  - A suggested direction.
- **suggestion (P2):** …
- **nitpick (P3):** …
- **question:** …
- **praise:** …

### Checked
- each item on the issue's checklist
- the tests, against the testing standard
- the commits

### Outside this change
- each problem that existed before this branch, proposed as an issue
```

- **The text follows [Writing](standards.md#writing).** The verdict comes first, because it says what happens next.
- **Findings are ordered by priority,** P1 first, then questions and praise.
- **Each finding leads with what is wrong,** with why it matters and the suggested direction beneath it. A review teaches in full, so the explanation takes the room it needs.
- **A suggested direction, not a patch.** The builder owns the fix.
- **Nothing to report reads "None."** under a heading.

### Labels

Each finding starts with a label saying what kind of comment it is. Most also carry a priority, in brackets.

| Label | Means | Priority |
|---|---|---|
| **issue** | something is wrong | P1 or P2 |
| **suggestion** | there is a better way | P2 or P3 |
| **nitpick** | a matter of taste | P3 |
| **question** | the reviewer can't tell | none |
| **praise** | a specific choice is right, and why | none |

Praise never flatters. It names a specific choice and says why it is right, so it teaches.

*Known as: [Conventional Comments](https://conventionalcomments.org/), with the priority as the decoration.*

### Priorities

| Priority | Means | For example | The builder |
|---|---|---|---|
| **P1** | Blocks the merge | wrong behaviour; a record lost or corrupted; a security hole; an item on the issue's checklist not done; a patch where the cause can be fixed; a check weakened | waits for the human to choose: fix it and continue, or rethink the approach |
| **P2** | Fixed in this pull request | a real gap that does no harm yet: a missing boundary test, a misleading name, a rule written in two places | fixes it, or declines it only with the human's yes |
| **P3** | Optional | a small simplification, or a matter of taste | fixes it, or declines it with a reason |

- **A question** is answered by the builder. The answer either settles it or becomes a finding.
- **A problem outside this change,** one that existed before the branch, becomes an issue, not a fix here. If it could lose a record or misdirect money, it goes to the human straight away rather than into the backlog.
- **A P1 is never quietly fixed.** The review runs to the end, the report leads with the P1, and the pull request body records that it was found and how it was resolved.

### Example

```markdown
## Review · feature-31-invoice-pdf-download · round 1

**Verdict:** fix and re-review

### Overall
The approach fits the issue and reuses the existing invoice renderer. The change reads as one piece across three commits, and nothing is missing beyond the findings below.

### Findings
- **suggestion (P2):** no test covers an invoice long enough to need a second page, at `tests/test_invoice_pdf.py:18`.
  - A check that only covers the typical case passes exactly when it is least needed.
  - Add an invoice that runs onto a second page.
- **nitpick (P3):** `render_doc` could be `render_invoice_pdf`, which says what it renders, at `invoices/pdf.py:12`.
- **question:** can a cancelled invoice still be downloaded? The issue doesn't say.
- **praise:** the PDF is built from the stored invoice rather than recalculated, at `invoices/pdf.py:30`, so the download always matches what the customer was billed.

### Checked
- each item on the issue's checklist
- the tests against the testing standard
- the commits

### Outside this change
- the invoice list loads every invoice at once, proposed as an issue
```

## Handback

A handback records where a session left off, so the next session can start from it. It is a record, so it is precise and impersonal, carries no meta-commentary, and fits on one screen.

### Where it goes

- **Work with an issue:** a comment on that issue.
- **Work without an issue:** the top of `~/.house-rules/handbacks/<repo>.md`, newest first, keeping the last five.

### Template

```markdown
## Handback · YYYY-MM-DD

**Next step:** the single proposed next action
**Open questions:** what is waiting on the human

**Where things stand:** the branch, whether it is clean, and open pull requests with their CI status
**Done:**
- what this session finished, with its commit hash

**Decided:**
- each decision made, with where it is recorded

**Watch for:** anything else the next session must know
```

- **The text follows [Writing](standards.md#writing).** The next step and the open questions come first, because they are what the next session acts on.
- **Every line is a fact,** so a handback fits on one screen, and its parts lead with bold labels rather than section headings.
- **Nothing to report reads "none".**

### Example

```markdown
## Handback · 2026-12-16

**Next step:** add the credit-note case once the open question is answered
**Open questions:** whether credit notes count toward the total

**Where things stand:** branch `feature-12-invoice-totals` is clean, and pull request #14 is open with CI passing
**Done:**
- validated invoice totals (a1b2c3d)
- added the logo preview to the settings page (d4e5f6a)

**Decided:**
- totals round half up, recorded in #12

**Watch for:** the staging deploy needs the new environment variable
```
