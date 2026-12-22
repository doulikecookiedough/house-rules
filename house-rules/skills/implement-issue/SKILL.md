---
name: implement-issue
description: Build a ready issue on its own branch, one planned commit at a time, with tests and checks at each commit, working as closely with the human as the issue's zone requires, then hand over to review. Use when the human says to start work on an issue, or when review findings need answering.
---

# Implement issue

**Starts from:** a ready issue, when the human says to start, from [`plan-work`](../plan-work/SKILL.md); or findings to answer, from [`review-code`](../review-code/SKILL.md).
**Hands to:** [`review-code`](../review-code/SKILL.md), run by a different agent, once the work is [done](../../rules.md#done) apart from the review.

This skill builds and commits on a local branch. It never opens a pull request or merges, and it pushes only fixes to a branch whose pull request is already open.

## Build

1. **Check before starting:** the issue is [ready to build](../../rules.md#ready-to-build), though paired work can start sooner; everything it depends on has merged; and the working tree is clean.
2. **Plan the commits,** following [Commits](../../rules.md#commits): for each one, its area, its description, the files it touches and its test. Look for an existing pattern first. Any judgement call the issue leaves open goes at the top, with a recommendation, so one yes settles it and approves the plan. The issue's [zone](../../rules.md#zones) sets whether the plan waits for the human's yes, and a zone the human has lowered for this issue applies instead.
3. **Branch** from the freshly fetched base, or production for a [hotfix](../../rules.md#releases), named `<topic>-<issue number>-<short description>`, where the topic is `feature`, `fix` or `chore`: for example, `feature-31-invoice-pdf-download`.
4. **Build one commit at a time:** the code and its test, following [Standards](../../standards.md), with the reproducing test first for a bug; then the fast checks in `custom/checks.md`; then the commit, after a yes on the diff when the work is paired.
5. **Finish:** read the whole diff as one change, as `review-code` will. Check [Done](../../rules.md#done) apart from the review, running the full checks and ticking each item on the issue's checklist. Then hand over to `review-code`: delegated work goes straight on, without waiting for the human.

Throughout, watch for the reasons to [stop and ask](../../rules.md#stop-and-ask), the patch smell first. The plan is a forecast: when building changes it, say so. A change to what the work does goes into the issue's checklist with its reason, as [Changing an issue](../../rules.md#changing-an-issue) says, and anything beyond the issue is a reason to stop and ask. Red work found inside a lower zone raises the zone, as [Changing a zone](../../rules.md#changing-a-zone) says.

## Answering a review

Findings are answered on the same branch, under the same rules, as [Reviews](../../rules.md#reviews) sets out for each priority. A question is answered, and an answer that shows a problem becomes a finding. A problem outside the change is proposed as an issue, through `plan-work`. Then check Done again and hand the fixes back to `review-code`. On an open pull request, push the fixes, and show any reply to a review comment to the human before posting it.

## If the session ends first

Give a [handback](../../templates.md#handback) in the conversation, and put what must last where the handback template says, so the next session can find its place from the issue and the branch.

## On GitHub

Branch from the fetched base with `git switch --no-track -c <branch> origin/<base>`, where `<base>` is the base branch named in `custom/about.md`, or production for a hotfix. `--no-track` stops the branch from treating the base as its upstream, so a later push can't land on the base by mistake. Tick a checklist item by editing the issue body with `gh issue edit <number> --body-file <file>`, so backticks and quotes reach GitHub unchanged.
