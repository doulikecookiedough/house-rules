---
name: open-pr
description: Take a reviewed branch to an open pull request (check Done, update from the base, and draft the text for the human to approve), then push, open it and watch its checks, reporting either that it is ready to merge or what failed and how to fix it. Use when review-code leaves nothing blocking.
---

# Open PR

**Starts from:** a branch from [`review-code`](../review-code/SKILL.md) with nothing blocking left.
**Hands to:** the human, who reviews the code and merges.

This skill pushes and opens a pull request only after the human approves its text. It never merges.

1. **Check [Done](../../rules.md#done)** in full, including the review's findings. Anything unmet goes back to `implement-issue`.
2. **Update from the base:** merge the freshly fetched base branch, or production for a [hotfix](../../rules.md#releases), into the work's branch, then run the full checks again. A conflict that isn't mechanical is a reason to stop and ask.
3. **Draft the text** in the shape of the [pull request template](../../templates.md#pull-request). From the review, only a P1 and how it was resolved goes in. Reread it as someone who wasn't there.
4. **Show the title and body, and end the turn.** The yes comes in the human's next message. It is never assumed, and the text is never shown and opened in the same turn. Changes go into the text before anything is pushed.
5. **Push and open:** confirm the current branch is the work's branch, since parallel working copies can switch it underneath a session; push it; open the pull request against the base, or production for a hotfix, with the approved text; and report the link.
6. **Watch the checks** until they finish, then report that the pull request is ready for the human, or that a check failed, with its cause and a recommended fix, in the shape [Stop and ask](../../rules.md#stop-and-ask) sets out. Nothing is fixed until the human says yes, and the fix goes through `implement-issue`. A check that passes on a re-run is reported as flaky, never quietly re-run, and a failure unrelated to the change, such as an outage, is reported as exactly that.

## On GitHub

`<base>` is the base branch named in `custom/about.md`, or production for a hotfix. Open the pull request with `gh pr create --base <base> --title "<title>" --body-file <file>`, so the body reaches GitHub unchanged, and read a failed check with `gh run view <run-id> --log-failed`.
