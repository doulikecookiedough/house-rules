# Pull request

A pull request is the permanent record of why a change exists and how it solves the problem. Commit messages are one line, so this is where the why lives. The test: someone a year from now, with only this pull request and its issue, can explain why the change was needed and why it is built this way.

It is a record, so it is precise and impersonal and carries no meta-commentary.

## Title

`<Topic>-<issue number>: <Title>`, matching the branch's topic and the issue: `Feature-31: Add invoice PDF downloads`. The topics are the branch topics: Feature, Fix and Chore. Work without an issue drops the number: `Chore: Update the test framework`.

## Template

```markdown
## Summary
- what changes, and for whom, in at most five bullets

## What this does
**The problem:** why this was needed, and for whom, linking the issue.
**The approach:** how it solves the problem, and why this approach over the others considered.
**Decisions:** each decision made along the way, with its reason.
**Zone:** green, yellow or red, and why.
**Diagram:** for a flow, a lifecycle, a race or a structure.

## Review and checks
- **Review:** what was fixed, what was declined and why, and any P1 with how it was resolved.
- **Checks:** the full checks that ran, and what was seen working.
- **Flags:** a commit over five files, a new commit area, or a departure from the approved plan, each with its reason.

## Follow-ups
- each issue opened for a problem outside this change

Closes #<issue>
```

- **The Summary can be read in ten seconds,** and the full story sits below it. *Known as: the inverted pyramid, as in the [profile](../profiles/default.md#communication).*
- **The approach names the options not taken.** Without them, the choice looks arbitrary, and someone eventually changes it back to the option already rejected.
- **The Diagram line follows the [diagram standards](../standards/diagrams.md)** and is left out when nothing calls for one. GitHub draws Mermaid diagrams in pull requests.
- **A line with nothing to report reads "None".**

## Example

````markdown
Feature-31: Add invoice PDF downloads

## Summary
- Customers can download any issued invoice as a PDF from the invoice page.
- The PDF is built from the stored invoice, so it always matches what was billed.

## What this does
**The problem:** Customers asked support for copies of their invoices, which staff exported by hand (#31).
**The approach:** The existing invoice renderer builds the PDF from the stored invoice at each download. Storing a generated PDF was considered and rejected: every stored copy would need regenerating whenever the invoice layout changed.
**Decisions:** Cancelled invoices can't be downloaded, as recorded in #31.
**Zone:** yellow. Changes a page customers rely on.
**Diagram:**

```mermaid
flowchart LR
    click["Download clicked"] --> check{"Issued, and the customer's own?"}
    check -- yes --> render["Rendered from the stored invoice"] --> sent["PDF sent"]
    check -- no --> refused["Refused"]
```

## Review and checks
- **Review:** one round. Added a test for an invoice that runs onto a second page; renamed `render_doc` to `render_invoice_pdf`; cancelled invoices are refused, as the issue now records.
- **Checks:** the full checks pass, and a three-page invoice was downloaded and opened in the running app.
- **Flags:** None.

## Follow-ups
- #34 The invoice list loads every invoice at once.

Closes #31
````
