---
name: open-pr
description: Take a reviewed branch to an open pull request (check the full Definition of Done, update from the base, and draft the text for the human to approve), then push, open it and watch its checks, reporting either that it is ready to merge or what failed and how to fix it. Use when review-code leaves nothing blocking.
---

# Open PR

**Starts from:** a branch from [`review-code`](../review-code/SKILL.md) with nothing blocking left.
**Hands to:** the human, who reviews the code and merges.

This skill pushes and opens a pull request only after the human approves its text. It never merges.

## 1. Check the Definition of Done

Check the whole [Definition of Done](../../rules/done.md), including the review's findings. Anything unmet goes back to `implement-issue`.

## 2. Update from the base

- **Fetch the base branch and merge it into the work's branch,** so the branch includes everything merged since it began, following [More than one agent](../../collaboration.md#more-than-one-agent).
- **A conflict that isn't mechanical** is a reason to stop and ask.
- **Run the full checks again** afterwards.

## 3. Draft the text

- **Write it in the shape of the [pull request template](../../templates/pull-request.md).**
- **From the review,** only a P1 and how it was resolved goes into the text. The rest stays in the review.
- **Reread it as someone who wasn't there,** then check it against the template's test: someone a year from now, with only this pull request and its issue, can explain why the change was needed and why it is built this way.

## 4. Show the text, then stop

- **Show the title and body, and end the turn.** The yes comes in the human's next message. It is never assumed, and the text is never shown and opened in the same turn.
- **Changes go into the text** before anything is pushed.

## 5. Push and open

1. **Confirm the current branch is the work's branch.** Parallel working copies can switch branches underneath a session.
2. **Push the branch,** and open the pull request against the base branch with the approved text.
3. **Report the link.**

## 6. Watch the checks

Watch the pull request's checks until they finish, then report one of two outcomes:

- **Ready:** every check passed, and the pull request is ready for the human to review and merge.
- **A check failed:** read its log and find the cause, then report it in the shape of [How to ask](../../collaboration.md#how-to-ask), with the fix recommended. Nothing is fixed until the human says yes. The fix then goes through `implement-issue`, and the checks are watched again.

Two kinds of failure are reported for what they are:

- **A check that fails, then passes on a re-run,** is reported as flaky. It is never quietly re-run until it passes.
- **A failure unrelated to the change,** such as an outage, is reported as exactly that, so no one fixes code that isn't broken.

## On GitHub

`<base>` is the base branch named in [`custom/about.md`](../../custom/about.md).

| Step | Command |
|---|---|
| Update from the base | `git fetch origin`, then `git merge origin/<base>` |
| Confirm the branch | `git branch --show-current` |
| Push | `git push -u origin <branch>` |
| Open the pull request | `gh pr create --base <base> --title "<title>" --body-file <file>` |
| Watch the checks | `gh pr checks <number> --watch` |
| Read a failed check's log | `gh run view <run-id> --log-failed` |
