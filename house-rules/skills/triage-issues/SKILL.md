---
name: triage-issues
description: Give issues that didn't come through write-issue a risk zone and a verdict on whether they are ready to build (one issue, several, or every open issue without a zone), then label them and leave a triage note once the human approves. Use when the human asks to triage issues, or when work turns to an issue that has no zone.
---

# Triage issues

**Starts from:** the issues the human names: one, several, or every open issue without a zone label, as when [`adopt-kit`](../adopt-kit/SKILL.md) has just been merged.
**Hands to:** [`implement-issue`](../implement-issue/SKILL.md) for an issue that is ready, or [`plan-work`](../plan-work/SKILL.md) for one that needs shaping.

This skill sorts and labels issues. It never rewrites one. An issue is reshaped only when it is picked to be built, through `plan-work` and `write-issue`.

*Known as: [triage](https://en.wikipedia.org/wiki/Triage), from emergency medicine. Every patient is sorted by urgency on arrival, and treated when their turn comes.*

## 1. Gather

- **Take the issues the human named.** For every open issue without a zone, list them oldest first.
- **Work in batches of about ten,** so a large backlog doesn't fill the session.
- **An issue that already has a zone** is triaged again only when the human names it.

## 2. Assess each issue

- **Read it:** the body, its comments, linked pull requests, and enough of the code it touches to place it.
- **Propose a zone and its reason,** following [Risk](../../rules/risk.md) and the repository's [risk zones](../../custom/risk-zones.md). When in doubt, choose the higher zone.
- **Give it a verdict:**
  - **Ready:** once its zone is confirmed, it meets [Ready to build](../../templates/issue.md#ready-to-build) as it stands.
  - **Needs work:** list what is missing against Ready to build.
  - **Too big:** it holds more than one slice, so it needs a plan.
  - **Close?:** it is already done, a duplicate, or out of date. Say which, and link the evidence.

## 3. Present the batch

Show the batch as one table in the conversation, and wait for the human's yes:

| Issue | Zone | Why this zone | Verdict | Missing, or evidence |
|---|---|---|---|---|
| #18 Export invoices as CSV | Yellow | Changes a report staff rely on | Needs work | A checklist, and an answer on the date format |
| #24 Fix the date on receipts | Green | A display fix, covered by a test | Ready | — |
| #9 Add a dark theme | — | — | Close? | Duplicate of #21 |

The human can change any row. One yes applies the whole batch.

## 4. Apply

For each approved row:

- **add the zone label,** and post a triage note as a comment;
- **or, if the human approved closing it,** close the issue with a comment saying why. A closed issue needs no zone.

**If a zone label doesn't exist yet** in the repository, stop and ask before applying anything. On a tracker without labels, the zone is recorded as [Risk](../../rules/risk.md#deciding-a-zone) says.

The triage note:

```markdown
## Triage · YYYY-MM-DD

**Zone:** yellow · changes a report staff rely on
**Verdict:** needs work
**Missing:** a checklist, and an answer on the date format
```

When the issue is reshaped later, its zone and reason move into the body's Zone line.

## On GitHub

| Step | Command |
|---|---|
| Open issues without a zone, oldest first | `gh issue list --state open --search '-label:"zone: green" -label:"zone: yellow" -label:"zone: red" sort:created-asc'` |
| Read an issue and its comments | `gh issue view <number> --comments` |
| Add the zone label | `gh issue edit <number> --add-label "zone: yellow"` |
| Post the triage note | `gh issue comment <number> --body-file <file>` |
| Close as a duplicate | `gh issue close <number> --duplicate-of <other>` |
| Close for another reason | `gh issue close <number> --reason "<completed or not planned>" --comment "<why>"` |
