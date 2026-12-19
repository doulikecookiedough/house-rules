---
name: gather-bearings
description: Find out where work stands (the last handback, what has changed since, anything stuck), then recap and propose the next step. Use before a session's first write, when a message picks up earlier work, or when the human asks for bearings.
---

# Gather bearings

This skill only reads. When something needs changing, it proposes the change.

1. **Read the last handback.** The work's issue is the one the human named, or else the one the current branch or its pull request names; read the latest handback comment on it. Without an issue, read the top of `~/.house-rules/handbacks/<repo>.md`, where `<repo>` is the repository's name. If there is no handback, say so.
2. **Check what has changed since the handback,** or without one, since the current branch's last commit. Fetch, then look at the current branch and any uncommitted work, new commits on the base branch, pull requests opened, merged or reviewed with their CI, and new issues and comments. Read the body of any new issue that touches the work.
3. **Spot anything stuck:** uncommitted work, a branch whose pull request has merged, failing CI, a review comment with no answer, or an open question from the handback.
4. **Recap and propose,** in the conversation voice and about five lines: where things were left, what has changed, anything stuck, and the proposed next step as a question. When there is nothing to report, say so plainly.
5. **Wait for the human's go,** unless the next step continues a delegated plan the human has already approved. Partway through a session, the write the human just asked for is the proposed next step, and it still waits, because the recap can turn up something that changes it.

> Good morning. Last time we finished the invoice totals and left one question open: whether credit notes count toward the total. Since then #15 merged and #14 passed CI, and your branch is clean. Once the credit-note question is settled, the next step is adding that case. Want to start there?

## On GitHub

`<base>` is the base branch named in `custom/about.md`.

| Check | Command |
|---|---|
| Branch and uncommitted work | `git status` |
| Remote changes | `git fetch` |
| New commits on the base branch | `git log --oneline HEAD..origin/<base>` |
| Open pull requests and CI | `gh pr list`, `gh pr checks <number>` |
| The work's issue and its comments | `gh issue view <number> --json title,body,comments` |
