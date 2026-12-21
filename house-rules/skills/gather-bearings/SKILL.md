---
name: gather-bearings
description: Find out where work stands (the work's issue, branch and pull request, what has changed, anything stuck), then recap and propose the next step. Use before a session's first write, when a message picks up earlier work, or when the human asks for bearings.
---

# Gather bearings

This skill only reads. When something needs changing, it proposes the change.

1. **Read where the work stands.** The work's issue is the one the human named, or else the one the current branch or its pull request names. Read its body, where the checklist shows what is done and holds any open question, then the branch's commits and its pull request. Without an issue, the branch and its commits are the record.
2. **Check what has changed since the branch's last commit.** Fetch, then look at the current branch and any uncommitted work, new commits on the base branch, merged work not yet released, pull requests opened, merged or reviewed with their CI, and new issues and comments. Read the body of any new issue that touches the work.
3. **Spot anything stuck:** uncommitted work, a branch whose pull request has merged, failing CI, a review comment with no answer, or an open question on the issue's checklist.
4. **Recap and propose,** in the conversation voice and about five lines: where things were left, what has changed, anything stuck, and the proposed next step as a question. When there is nothing to report, say so plainly.
5. **Wait for the human's go,** unless the next step continues a delegated plan the human has already approved. Partway through a session, the write the human just asked for is the proposed next step, and it still waits, because the recap can turn up something that changes it.

> Good morning. Last time we finished the invoice totals and left one question open: whether credit notes count toward the total. Since then #15 merged and #14 passed CI, and your branch is clean. Once the credit-note question is settled, the next step is adding that case. Want to start there?

## On GitHub

`<base>` is the base branch named in `custom/about.md`. Read an issue with `gh issue view <number> --json title,body,comments`, because outside a terminal `--comments` prints only the comments, without the title and body.
