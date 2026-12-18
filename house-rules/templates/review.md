# Review

A review is an independent check of a change against its issue and the house rules, written for the builder to act on. It is a record, so it is precise and impersonal and carries no meta-commentary.

## Where it goes

- **A branch before its pull request:** the conversation. `open-pr` carries only a P1 into the pull request body, and a handback carries the review if the session ends first.
- **An open pull request:** review comments on it, posted only after the human's yes.

## Template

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

- **The text follows [Writing](../standards/writing.md).** The verdict comes first, because it says what happens next.
- **Findings are ordered by priority,** P1 first, then questions and praise.
- **Each finding leads with what is wrong,** with why it matters and the suggested direction beneath it. A review teaches in full, so the explanation takes the room it needs.
- **A suggested direction, not a patch.** The builder owns the fix.
- **Nothing to report reads "None."** under a heading.

## Labels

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

## Priorities

| Priority | Means | For example | The builder |
|---|---|---|---|
| **P1** | Blocks the merge | wrong behaviour; a record lost or corrupted; a security hole; an item on the issue's checklist not done; a patch where the cause can be fixed; a check weakened | waits for the human to choose: fix it and continue, or rethink the approach |
| **P2** | Fixed in this pull request | a real gap that does no harm yet: a missing boundary test, a misleading name, a rule written in two places | fixes it, or declines it only with the human's yes |
| **P3** | Optional | a small simplification, or a matter of taste | fixes it, or declines it with a reason |

- **A question** is answered by the builder. The answer either settles it or becomes a finding.
- **A problem outside this change,** one that existed before the branch, becomes an issue, not a fix here. If it could lose a record or misdirect money, it goes to the human straight away rather than into the backlog.
- **A P1 is never quietly fixed.** The review runs to the end, the report leads with the P1, and the pull request body records that it was found and how it was resolved.

## Example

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
