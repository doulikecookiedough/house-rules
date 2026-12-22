# Templates

The shape of each record agents write. Angle brackets say what goes where, and the text follows [Writing](standards.md#writing). Records are precise and impersonal, as [How we talk](profile.md#how-we-talk) says.

## Issue

The title is an imperative, like a commit line, with no prefix: "Add credit notes to invoices".

```markdown
**Zone:** <green, yellow or red> · <why>

<What exists today and why it needs to change, with links. For a bug: the steps to reproduce it, what happens, and what should.>

<What changes, as the next part of the story: how it will behave, the choices already settled with their reasons, and anything the builder can't safely decide alone, such as a rule that must hold or the order work must merge in. How it's built is left to the commits and the pull request. Link the parent, anything that must merge first, and any issue covering work a reader would expect here.>

- [ ] <A piece of the work, concrete enough that someone can check it's done>
```

The checklist holds only the work, with the reasons [Changing an issue](rules.md#changing-an-issue) adds once the issue is ready. A question still open becomes an item, such as "Check which date format the bank's import expects", or is settled before the issue is ready. A parent issue's checklist lists its slices by number, and the parent has no zone, because it is never built.

```markdown
Title: Add the credit note record, switched off
Label: zone: yellow

**Zone:** yellow · a new data model, not yet used

Refunds are corrected by hand today, so invoice totals and the ledger disagree. Nothing records a reduction to an issued invoice.

This slice adds a credit note with an amount and a reason against one invoice. A credit note can't take the balance below zero, because overpayments are a separate feature. A switch keeps credit notes off until #22 shows them and #23 issues them. Part of #20.

- [ ] Add a credit note record with an amount and a reason, saved against an invoice
- [ ] Reject a credit note that would take the invoice balance below zero
- [ ] Keep credit notes behind a switch that's off
```

## Plan

A plan lives in the conversation until the human approves it, then becomes issues.

```markdown
## Plan · <the goal in a few words>

<What exists and why it needs to change, then what changes, as one story.>

**Done when:**
- [ ] <an outcome someone can check, not an activity>

**Slices:**
| # | Slice | Zone | Why | Depends on |
|---|---|---|---|---|
| 1 | <a piece that ships on its own> | <zone> | <reason> | — |

**Decisions needed:**
- **<a short name>:** <the question>, with a recommendation

<A diagram, when the work involves a flow, a lifecycle, a race or a structure.>
```

## Pull request

The test: someone a year from now, with only the pull request and its issue, can explain why the change was needed and why it is built this way.

```markdown
<Feature, Fix or Chore>-<issue>: <the issue's title>

## Summary
- <What changes, in the imperative, like a commit line: five bullets at most>

## What this does
<Why it was needed and what changes, as a reader who wasn't there would meet them. Then why it is built this way, with the options not taken. It keeps whatever detail a reader needs, as one connected explanation rather than a walk through the commits.>

## After deploy
- [ ] <A step someone must do once it ships, and how to check it worked, ticked when done. Left out when nothing needs doing.>

Closes #<issue>.
```

A P1 found in review, a departure from the approved plan, a commit over five files and a new commit area each get a sentence with the reason, and so does what was seen working where a test can't show it. Work without an issue drops the number and the `Closes` line.

```markdown
Feature-31: Add invoice PDF downloads

## Summary
- Add a Download PDF button to each issued invoice's page
- Refuse downloads of cancelled invoices and of other customers' invoices

## What this does
Customers asked support for copies of their invoices, which staff exported by hand. Each issued invoice's page now has a Download PDF button, open only to the customer it belongs to. A cancelled invoice can't be downloaded, because it no longer stands as a bill.

The PDF is built from the stored invoice at each download, so it always matches what was billed. Storing generated PDFs was rejected: every stored copy would need regenerating whenever the layout changed.

Closes #31.
```

## Review

A review goes in the conversation for a branch, or as comments on an open pull request after the human's yes.

```markdown
## Review · <branch or pull request> at <commit> · round <n>

**Verdict:** <ready for a pull request, fix and re-review, a P1 for the human, or only the named fixes checked>

**Overall:** <the change as a whole: the approach, its fit, and anything missing>

**Findings:**
- **<label> (<P1, P2 or P3>):** <what is wrong>, at `<path:line>`
  - <why it matters, and the principle behind it>
  - <a suggested direction, not a patch>

**Checked:** <each checklist item, the tests, the commits, and in a later round, each earlier finding>

**Outside this change:** <each problem that predates the branch, proposed as an issue>
```

Findings come in [priority](rules.md#reviews) order, then questions and praise. Each starts with a label: **issue** (something is wrong, P1 or P2), **suggestion** (a better way, P2 or P3), **nitpick** (taste, P3), **question** (the reviewer can't tell), or **praise** (a specific choice is right, and why). Nothing to report reads "None."

## Handback

A handback is the summary that ends a session, given in the conversation. What the next session must find goes where it reads: an open question or an unfixed review finding as an item on the issue's checklist, progress in the commits and the branch, and a review of an open pull request in its comments. Work without an issue, such as an adoption, keeps an open question in the conversation, and proposes an issue for it if the session ends first. It fits on one screen, and nothing to report reads "none".

```markdown
## Handback · <YYYY-MM-DD>

**Next step:** <the single proposed next action>
**Open questions:** <what is waiting on the human>
**Where things stand:** <the branch, whether it is clean, and open pull requests with their CI>
**Done:** <what this session finished, with commit hashes>
**Decided:** <each decision, and where it is recorded>
**Watch for:** <anything else the next session must know>
```
