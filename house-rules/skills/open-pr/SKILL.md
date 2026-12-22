---
name: open-pr
description: Take a reviewed branch to an open pull request (check Done, update from the base, and draft the text for the human to approve), then push, open it and watch its checks, reporting either that it is ready to merge or what failed and how to fix it. Use when review-code leaves nothing blocking.
---

# Open PR

This skill takes a branch that [`review-code`](../review-code/SKILL.md) left with nothing blocking to an open pull request, following the [guidelines](../README.md). It pushes and opens only after the human approves the text, and it never merges: the human reviews the code and merges.

## Open the pull request

1. **Check [Done](../implement-issue/SKILL.md#done)** in full, including the review's findings. Anything unmet goes back to `implement-issue`.
2. **Update from the base:** merge the freshly fetched base branch, or production for a [hotfix](#releasing), into the work's branch, then run the full checks again. A conflict that isn't mechanical is a reason to stop and ask.
3. **Draft the text** in [the pull request's format](#the-pull-request). From the review, only a P1 and how it was resolved goes in. Reread it as someone who wasn't there.
4. **Show the title and body, and end the turn.** The yes comes in the human's next message. It is never assumed, and the text is never shown and opened in the same turn. Changes go into the text before anything is pushed.
5. **Push and open:** confirm the current branch is the work's branch, since parallel working copies can switch it underneath a session; push it; open the pull request against the base, or production for a hotfix, with the approved text; tick the issue's checklist items the work did; and report the link.
6. **Watch the checks** until they finish, then report that the pull request is ready for the human, or that a check failed, with its cause and a recommended fix, in the shape [Asking the human](../README.md#asking-the-human) sets out. Nothing is fixed until the human says yes, and the fix goes through `implement-issue`. A check that passes on a re-run is reported as flaky, never quietly re-run, and a failure unrelated to the change, such as an outage, is reported as exactly that.

## The pull request

The test: someone a year from now, with only the pull request and its issue, can explain why the change was needed and why it is built this way.

```markdown
<Feature, Fix or Chore>-<issue>: <the issue's title>

## Summary
- <What changes, in the imperative, like a commit line: five bullets at most>

## What this does
<Why it was needed and what changes, as a reader who wasn't there would meet them. Then why it is built this way, with the options not taken. It keeps whatever detail a reader needs, as one connected explanation rather than a walk through the commits.>

## After deploy
- [ ] <A step someone must do once it ships, and how to check it worked, ticked when done. Left out when nothing needs doing.>

Closes #<issue>.
```

A P1 found in review, a departure from the approved plan, a commit over five files and a new commit area each get a sentence with the reason, and so does what was seen working where a test can't show it. Work without an issue drops the number and the `Closes` line.

```markdown
Feature-31: Add invoice PDF downloads

## Summary
- Add a Download PDF button to each issued invoice's page
- Refuse downloads of cancelled invoices and of other customers' invoices

## What this does
Customers asked support for copies of their invoices, which staff exported by hand. Each issued invoice's page now has a Download PDF button, open only to the customer it belongs to. A cancelled invoice can't be downloaded, because it no longer stands as a bill.

The PDF is built from the stored invoice at each download, so it always matches what was billed. Storing generated PDFs was rejected: every stored copy would need regenerating whenever the layout changed.

Closes #31.
```

## Releasing

The repository's `AGENTS.md` or `CLAUDE.md` says how it releases. The step that ships to production, a merge or a tag, is the human's, and it is the release. Before it, the agent drafts the release pull request, the tag message and the notes, with dependency updates in one line, for one yes. That yes covers opening the release pull request and what follows the release:

- tagging it when releases are tagged, unless the tag itself ships;
- publishing the notes;
- bringing the base level with production by fast-forward, or else by merging production in, stopping to ask at a conflict that isn't mechanical;
- listing the After deploy steps for the human.

A problem on production, such as a failing check or a bug, is fixed on the base and shipped with the next release, or, when it can't wait, as a hotfix with production as its base, so unreleased work stays out of it. The agent recommends which by severity, and the human decides. A hotfix's pull request is its release pull request.

## On GitHub

`<base>` is the base branch the repository's `AGENTS.md` or `CLAUDE.md` names, or production for a hotfix. Open the pull request with `gh pr create --base <base> --title "<title>" --body-file <file>`, so the body reaches GitHub unchanged, tick checklist items by editing the issue body with `gh issue edit <number> --body-file <file>`, and read a failed check with `gh run view <run-id> --log-failed`.
