---
name: plan-work
description: Turn new work into issues (shape a plan with what done means, slices with risk zones and the decisions needed, then once the human approves it, create or update the issues), and give issues without a zone a zone and a verdict. Use when the human describes new work, asks for an issue, picks an issue that isn't ready, or asks to triage issues.
---

# Plan work

**Starts from:** the human describing new work, an issue picked to build that isn't ready, or issues to triage.
**Hands to:** [`implement-issue`](../implement-issue/SKILL.md), when the human says to start.

This skill writes plans and issues. It never writes code or starts the work. If a zone label doesn't exist yet, it stops and asks before creating or labelling anything; on a tracker without labels, the Zone line alone records the zone.

## New work

1. **Understand.** Restate the goal in one sentence, and why it matters. Read the code, planning documents and related issues it touches, so the plan neither duplicates nor contradicts them. If the request is unclear, ask before shaping anything.
2. **Shape the plan** in the shape of the [plan template](../../templates.md#plan): the story, what done means as outcomes someone can check, slices that each ship on their own as one issue and one pull request, and the decisions needed, each with a recommendation. Each slice gets a zone and its reason, following [Deciding a zone](../../rules.md#deciding-a-zone), and a red slice is split where it can be. Product, domain, legal, money and security questions are never guessed. Small work is a plan with one slice.
3. **Present it and wait for approval.** Changes go into the plan itself. For small work, a one-slice plan and its issue's text are shown and approved together, in place of steps 3 and 5.
4. **Draft the issues** from the approved plan word for word, in the shape of the [issue template](../../templates.md#issue). One slice becomes one issue. Several become a parent issue, whose checklist lists the slices, plus one issue per slice; the plan's Done when is shared out among the slices' checklists. Check each against [Ready to build](../../rules.md#ready-to-build), and say what is missing.
5. **Show the full text of every issue at once,** with its title and zone label, and wait for one yes for the set.
6. **Create them:** the parent first, then each slice with its zone label, linking the parent, then the parent's checklist with each slice's number. Report the links. Work starts only when the human says so.

## An existing issue

An issue picked to build that isn't [ready](../../rules.md#ready-to-build) is shaped as new work, starting from what its author observed, such as the steps to reproduce a bug. It is then updated in place rather than replaced by a new issue, following [Changing an issue](../../rules.md#changing-an-issue). With several slices, it becomes the parent, and its zone label moves to the slices. When someone other than the human wrote it, their text is kept at the end of the body under **Original report**.

## Triage

For the issues the human names, or every open issue without a zone, oldest first in batches of about ten:

1. **Read each one:** the body, its comments, linked pull requests, and enough of the code to place it.
2. **Propose a zone and its reason,** following [Deciding a zone](../../rules.md#deciding-a-zone), and a verdict: ready, needs work (with what's missing), too big (it needs a plan), or close (done, a duplicate or out of date, with the evidence).
3. **Show the batch as one table** and wait for a yes, which applies the whole batch:

   | Issue | Zone | Why | Verdict | Missing, or evidence |
   |---|---|---|---|---|
   | #18 Export invoices as CSV | Yellow | Changes a report staff rely on | Needs work | A checklist |
   | #9 Add a dark theme | — | — | Close | Duplicate of #21 |

4. **Apply it:** add each zone label and put the Zone line, with its reason, at the top of the body. Close each issue approved for closing, with a comment saying why.

## On GitHub

| Step | Command |
|---|---|
| Check the zone labels | `gh label list --search zone` |
| Create an issue | `gh issue create --title "<title>" --body-file <file> --label "zone: yellow"` |
| Update an issue's body | `gh issue edit <number> --body-file <file>` |
| Add a zone label | `gh issue edit <number> --add-label "zone: yellow"` |
| Open issues without a zone, oldest first | `gh issue list --state open --search '-label:"zone: green" -label:"zone: yellow" -label:"zone: red" sort:created-asc'` |
| Read an issue and its comments | `gh issue view <number> --json title,body,comments` |
| Close as a duplicate | `gh issue close <number> --duplicate-of <other>` |
| Close for another reason | `gh issue close <number> --reason "<completed or not planned>" --comment "<why>"` |

The body goes in a file, so backticks and quotes reach GitHub unchanged.
