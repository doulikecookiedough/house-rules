---
name: gather-bearings
description: Find out where work stands (the last handback, what has changed since, anything stuck), then recap and propose the next step. Use when a session picks up earlier work, before its first write, or when the human asks for bearings.
---

# Gather bearings

This skill only reads. It never switches branches, pulls, commits or changes anything else. When something needs changing, it proposes the change.

## 1. Read the last handback

- **If the work has an issue,** read the latest handback comment on that issue. The work's issue is the one named by the current branch or its pull request.
- **Otherwise,** read the top entry of `~/.house-rules/handbacks/<repo>.md`.
- **If there is no handback,** say so, and rely on the next two steps.

## 2. Check what has changed since

Fetch first. Fetching updates what the repository knows about the remote, and changes nothing in the working copy.

- the current branch, and whether it has uncommitted work;
- new commits on the base branch, the one pull requests target;
- pull requests opened, merged or reviewed, with their CI status;
- new issues, and new comments on the work's issue or pull request.

## 3. Spot anything stuck

- uncommitted work, because new work never starts on top of it;
- a branch whose pull request has already merged;
- failing CI;
- a review comment with no answer;
- an open question from the handback that is still unanswered.

## 4. Recap and propose

In the conversation voice, in about five lines, cover:

- where things were left;
- what has changed since;
- anything stuck;
- the proposed next step, as a question.

When it runs partway through a session, before a write the human has just asked for, that write is the proposed next step. A paired session still waits for the go, because the recap can turn up something that changes the request, such as uncommitted work or a pull request that has already merged.

When there is nothing to report, say so plainly. Then:

- **when paired,** wait for the human's go;
- **when delegated,** continue with the approved plan.

> Good morning. Last time we finished the invoice totals and left one question open: whether credit notes count toward the total. Since then, pull request #14 passed CI and #15 merged. Your branch is clean. Once the credit-note question is settled, the next step is adding that case. Want to start there?

## On GitHub

`<base>` is the base branch named in [`custom/about.md`](../../custom/about.md).

| Check | Command |
|---|---|
| Branch and uncommitted work | `git status` |
| Remote changes | `git fetch` |
| New commits on the base branch | `git log --oneline HEAD..origin/<base>` |
| Open pull requests and CI | `gh pr list`, `gh pr checks <number>` |
| The work's issue and its comments | `gh issue view <number> --comments` |
