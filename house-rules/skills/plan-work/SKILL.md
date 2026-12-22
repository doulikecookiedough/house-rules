---
name: plan-work
description: Turn new work into issues (a plan with what done means, slices with risk zones and the decisions needed, then the issues once the human approves), shape an issue that isn't ready, and give issues without a zone a zone and a verdict. Use when the human describes new work, asks for an issue, picks an issue that isn't ready, or asks to triage issues.
---

# Plan work

This skill writes plans and issues, following the [guidelines](../README.md). It never writes code or starts the work: when the human says to start, [`implement-issue`](../implement-issue/SKILL.md) takes over.

## New work

1. **Understand.** Restate the goal in one sentence, and why it matters. Read the code, documents and related issues it touches, so the plan neither duplicates nor contradicts them, and ask if the request is unclear. A plan already shaped in the conversation, such as review findings the human agreed with, goes into the plan as it stands.
2. **Shape the plan** in [the plan's format](#the-plan): the story, what done means as outcomes someone can check, slices that each ship on their own, and every choice about what the work does that the conversation hasn't settled, each with a recommendation. Each slice gets a [zone](../README.md#zones) and its reason, and a red slice is split where it can be. Product, domain, legal, money and security questions are never guessed. Small work is a plan with one slice.
3. **Draft the issues** from the plan word for word, in [the issue's format](#the-issue), with each decision written in as its recommendation. One slice becomes one issue; several become a parent issue listing the slices, plus one issue per slice. Check each is [ready to build](#ready-to-build), and say what is missing.
4. **Present the plan with the full text of every issue,** each with its title and zone label, and wait for one yes for the set. Any change goes into the plan and the issues before anything is created.
5. **Create them,** the parent first, then each slice with its zone label, and report the links. If a zone label doesn't exist yet, ask before creating it.

An issue picked to build that isn't ready is shaped the same way, starting from what its author observed, such as the steps to reproduce a bug, and is updated in place. With several slices, it becomes the parent. Text that someone other than the human wrote is kept at the end, under **Original report**.

## Ready to build

Delegated work starts only from an issue that is ready. Paired work can start sooner, writing each answer into the issue as it's settled.

- [ ] the story tells what exists, why it needs to change, and what changes
- [ ] the checklist holds the pieces of the work, each concrete enough to check
- [ ] the zone is set, and the human has confirmed it
- [ ] no question about the product, the domain, legal matters, money or security is open
- [ ] everything it depends on has merged

## Changing an issue

- **Once an issue is ready, its story stays as first written,** and the checklist is what changes: a piece of work added or changed is edited into it, worded as decided and with its reason, and a dropped one comes out as "Nothing is dropped unnoticed" says. Where the two differ, the checklist is the work. A change of zone goes on the Zone line, as the [guidelines](../README.md#zones) say.
- **How the work changed goes in the pull request,** with the decisions along the way and their outcomes, and the commits hold the detail. No comment records a change.
- **Nothing is dropped unnoticed.** Before a body is replaced, compare it with the old one and name anything left out, with its reason, for the human to confirm.

## Triage

For the issues the human names, or every open issue without a zone, oldest first in batches of about ten: read each one with its comments and linked pull requests, then propose a zone with its reason and a verdict, which is ready, needs work, too big for one issue, or close, with the evidence. Show the batch as one table and wait for one yes, then add each zone label and Zone line, and close each issue approved for closing with a comment saying why.

| Issue | Zone | Why | Verdict | Missing, or evidence |
|---|---|---|---|---|
| #18 Export invoices as CSV | Yellow | Changes a report staff rely on | Needs work | A checklist |
| #9 Add a dark theme | — | — | Close | Duplicate of #21 |

## The issue

The title is an imperative, like a commit line, with no prefix: "Add credit notes to invoices".

```markdown
**Zone:** <green, yellow or red> · <why>

<What exists today and why it needs to change, with links. For a bug: the steps to reproduce it, what happens, and what should.>

<What changes, as the next part of the story: how it will behave, the choices already settled with their reasons, and anything the builder can't safely decide alone, such as a rule that must hold or the order work must merge in. Link the parent and anything that must merge first.>

- [ ] <A piece of the work, concrete enough that someone can check it's done>
```

The checklist holds only the work, with the reasons [Changing an issue](#changing-an-issue) adds once the issue is ready. A question still open becomes an item, such as "Check which date format the bank's import expects", or is settled before the issue is ready. A parent issue lists its slices by number, and has no zone, because it is never built.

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

## The plan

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

## On GitHub

An issue's body goes in a file, as in `gh issue create --title "<title>" --body-file <file> --label "zone: yellow"`, so backticks and quotes reach GitHub unchanged. Check the zone labels with `gh label list --limit 100`, because it lists only 30 by default. The open issues without a zone, oldest first:

```sh
gh issue list --state open --search '-label:"zone: green" -label:"zone: yellow" -label:"zone: red" sort:created-asc'
```
