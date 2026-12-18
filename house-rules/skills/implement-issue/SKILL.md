---
name: implement-issue
description: Build a ready issue on its own branch, one planned commit at a time, with tests and checks at each commit, working as closely with the human as the issue's zone requires, then check the Definition of Done and hand over to review. Use when the human says to start work on an issue, or when review findings need answering.
---

# Implement issue

**Starts from:** a ready issue, when the human says to start, from [`write-issue`](../write-issue/SKILL.md) or [`triage-issues`](../triage-issues/SKILL.md); or findings to answer, from [`review-code`](../review-code/SKILL.md).
**Hands to:** [`review-code`](../review-code/SKILL.md), run by a different agent, once the work meets the Definition of Done apart from the review.

This skill builds and commits on a local branch. It never opens a pull request or merges, and it pushes only fixes to a branch whose pull request is already open.

## 1. Check before starting

- **The issue is [ready to build](../../templates/issue.md#ready-to-build).** Paired work can start sooner, settling open decisions as it goes.
- **Everything it depends on has merged.**
- **The working tree is clean** and the base branch is freshly fetched. Work never starts on top of uncommitted work.
- **The zone sets the way of working:**

| Zone | The commit plan | Each commit |
|---|---|---|
| **Red** | Approved by the human | Approved by the human, after seeing the diff |
| **Yellow** | Approved by the human before building | Made by the agent |
| **Green** | Shown to the human, with no wait | Made by the agent |

A zone the human has lowered for this issue, as recorded in the issue, applies instead.

## 2. Branch

One issue, one branch, from the freshly fetched base, named `<topic>-<issue number>-<short description>`: for example, `feature-31-invoice-pdf-download`.

- **feature:** new behaviour;
- **fix:** a bug;
- **chore:** upkeep, such as dependencies, tooling and docs.

## 3. Plan the commits

- **Look for existing patterns first.** When the work repeats a pattern for the third time, plan the refactor as its own commit ahead of the change, following [Reuse or refactor](../../standards/code.md#reuse-or-refactor).
- **List the commits,** following [Commits](../../rules/commits.md): for each one, its area, its description, the files it touches and its test.
- **The plan is a forecast,** so it stays in the conversation and isn't recorded. When building changes it, say so.
- **A change to what the work does or why** is recorded in the issue, following [Changing an issue](../../templates/issue.md#changing-an-issue), and anything beyond the issue is a reason to stop and ask. A choice about how it's built goes in the commits and the pull request.

## 4. Build one commit at a time

For each commit:

1. **Write the code and its test,** following [Code](../../standards/code.md), [Security](../../standards/security.md) and [Testing](../../standards/testing.md). For a bug, the test that reproduces it comes first.
2. **Run the fast checks** listed in [this repository's checks](../../custom/checks.md).
3. **Commit,** following [Commits](../../rules/commits.md). When paired, show the diff and wait for a yes first.

Throughout, watch for the signals to [stop and rethink](../../collaboration.md#stop-and-rethink-the-approach-may-be-wrong), the patch smell first, and to [stop and ask](../../collaboration.md#stop-and-ask-the-decision-isnt-the-agents). Red work found inside a lower-zone issue raises the zone and stops the work, following [Changing a zone](../../rules/risk.md#changing-a-zone).

Teaching stays light while building: the concept behind a choice, named in a line.

## 5. Finish

- **Read the whole diff as one change** before handing over, asking the questions `review-code` asks first: the approach, the fit, anything missing, and whether it reads as one change.
- **Check the [Definition of Done](../../rules/done.md),** apart from the review. Run the full checks, and tick each item on the issue's checklist as it is done.
- **Hand over to `review-code`,** run by a different agent that reads only the issue and the diff.

## Answering a review

Findings from `review-code`, review comments on an open pull request, and approved fixes for failed checks are answered on the same branch, following the same rules as building. For each finding:

- **P1:** wait for the human to choose: fix it and continue, or rethink the approach.
- **P2:** fix it, or decline it only with the human's yes.
- **P3:** fix it, or decline it with a reason.
- **Question:** answer it. An answer that shows a problem becomes a finding.
- **Outside this change:** propose an issue, through `write-issue`.

Each fix is a normal commit. Then check the Definition of Done again and hand the fixes back to `review-code`. On an open pull request, push the fixes, and show any reply to a review comment to the human before posting it.

## If the session ends first

Leave a [handback](../../templates/handback.md) on the issue. The commits show what is done, and the handback says what comes next.

## On GitHub

`<base>` is the base branch named in [`custom/about.md`](../../custom/about.md).

| Step | Command |
|---|---|
| Check for uncommitted work | `git status` |
| Fetch the base | `git fetch origin` |
| Branch from the base | `git switch --no-track -c <branch> origin/<base>` |
| Tick an item on the issue's checklist | `gh issue edit <number> --body-file <file>` |
| Leave a handback | `gh issue comment <number> --body-file <file>` |
| Push fixes to an open pull request | `git push` |

`--no-track` stops the new branch from treating the base as its upstream, so a later push can't land on the base by mistake.
