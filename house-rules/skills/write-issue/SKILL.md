---
name: write-issue
description: Turn an approved plan into issues in the house format (one issue for one slice, or a parent issue plus one issue per slice), each with its zone label and checked against Ready to build, then create them once the human approves the text. Use when a plan is approved, or when the human asks for an issue to be written.
---

# Write issue

**Starts from:** a plan the human has approved, from [`plan-work`](../plan-work/SKILL.md).
**Hands to:** `implement-issue`, when the human says to start.

This skill writes and creates issues. It never starts the work.

## 1. Start from the plan

- **Take the approved plan word for word.** Rewording it loses detail, and every hand-off that summarises loses a little more.
- **If there is no approved plan,** run `plan-work` first. For a change that fits in one slice, that is quick, and the human approves the plan and the issue text together.

## 2. Draft the issues

Draft them in the shape of the [issue template](../../templates/issue.md):

- **One slice:** the plan becomes one issue.
- **Several slices:** a parent issue holds the plan, and each slice becomes its own issue, part of the parent.
- **Titles** are short descriptions in the imperative.
- **Each decision** in the plan now records the human's answer.
- **Each slice issue** gets its zone as a label, with the reason in the body. The parent gets no zone.

## 3. Check each issue is ready

Check each issue against [Ready to build](../../templates/issue.md#ready-to-build). An issue that isn't ready can still be created, but say what is missing when presenting it: delegated work can't start from it until that is settled.

## 4. Present and wait

- **Show the full text of every issue at once,** with its title and zone label, and wait for the human's yes. One yes covers the set.
- **Changes go into the text** before anything is created.

## 5. Create

Create the issues in this order, so every link points at an issue that already exists:

1. the parent, if there is one;
2. each slice, with its zone label, and the parent's number on its Part of line;
3. the parent's slice table, updated with each slice's issue number.

Then report each issue's number and link. Work starts only when the human says so.

**If a zone label doesn't exist yet** in the repository, stop and ask before creating anything.

## On GitHub

| Step | Command |
|---|---|
| Check the zone labels exist | `gh label list --search zone` |
| Create an issue | `gh issue create --title "<title>" --body-file <file> --label "zone: yellow"` |
| Update the parent's slice table | `gh issue edit <number> --body-file <file>` |

The body goes in a file rather than on the command line, so backticks and quotes in it reach GitHub unchanged.
