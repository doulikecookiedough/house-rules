---
name: gather-bearings
description: Finds out where work stands (the work's issue, branch and pull request, what has changed, anything stuck), then recaps and proposes the next step. Use before a session's first write, when a message picks up earlier work, when the human asks for bearings, or when a session ends.
---

# Gather bearings

This skill only reads, following the [guidelines](../README.md). When something needs changing, it proposes the change.

1. **Read where the work stands.** The work's issue is the one the human named, or else the one the current branch or its pull request names. Read its body, where the checklist shows what is done and holds any open question, then the branch's commits and its pull request. Without an issue, the branch and its commits are the record.
2. **Check what has changed since the branch's last commit.** Fetch, then look at the current branch and any uncommitted work, new commits on the base branch, merged work not yet released, pull requests opened, merged or reviewed with their checks, and new issues and comments. Read the body of any new issue that touches the work.
3. **Spot anything stuck:** uncommitted work, a branch whose pull request has merged, a failing check, a review comment with no answer, or an open question on the issue's checklist.
4. **Recap and propose** in about five lines: where things were left, what has changed, anything stuck, and one proposed next step as a question. When there is nothing to report, say so plainly.
5. **Wait for the human's go,** unless the next step continues a plan the human has already approved. Partway through a session, the write the human just asked for is the proposed next step, and it still waits, because the recap can turn up something that changes it.

## The recap

> Good morning. Last time we finished the invoice totals and left one question open: whether credit notes count toward the total. Since then #15 merged and #14 passed its checks, and your branch is clean. Once the credit-note question is settled, the next step is adding that case. Want to start there?

## At the end of a session

When the human ends a session, give the same recap for whoever picks up next, and put what they must find where they will read it: an open question or an unfixed review finding as an item on the issue's checklist, with its reason, and progress in the commits. Recording it on the issue waits for the human's yes.

## On GitHub

The base branch is the one the project's `AGENTS.md` or `CLAUDE.md` names. Read an issue with `gh issue view <number> --json title,body,comments`, because outside a terminal `--comments` prints only the comments, without the title and body.
