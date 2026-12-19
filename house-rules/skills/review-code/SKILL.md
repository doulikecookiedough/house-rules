---
name: review-code
description: Review a change independently against its issue and the house rules (a branch ready for its pull request, or an open pull request the human names) at the depth its risk zone calls for, then report findings with Conventional Comments labels and P1, P2 and P3 priorities. Use when a build is ready for review, or when the human asks for a review.
---

# Review code

**Starts from:** a branch from [`implement-issue`](../implement-issue/SKILL.md) that meets the Definition of Done apart from the review, an adoption branch from [`adopt-kit`](../adopt-kit/SKILL.md), or an open pull request the human names.
**Hands to:** [`open-pr`](../open-pr/SKILL.md) once nothing blocking is left, or back to [`implement-issue`](../implement-issue/SKILL.md) to answer the findings, or to [`adopt-kit`](../adopt-kit/SKILL.md) for an adoption.

This skill reads and reports. It never changes the code: the builder fixes what the review finds.

## 1. Start fresh

- **The reviewer is a different agent from the builder:** a new session, or a sub-agent given only the issue number and the branch, or for an adoption, the branch and `adopt-kit`, following [More than one agent](../../collaboration.md#more-than-one-agent).
- **It reads** the issue, the diff against the base, the code around the diff, and the house rules.
- **It doesn't read** the builder's conversation or reasoning. That is what keeps its view independent.
- **Paired work is reviewed too.** The human saw the builder's reasoning at every step, so the reviewer is the only view that hasn't.

## 2. Read the change as a whole

Before checking any line, read the whole diff end to end as one change, and answer:

- **Is it the right approach** for the problem the issue describes, or does it work around the problem?
- **Does it fit the codebase?** It follows the patterns already there, or has a reason not to.
- **Is anything missing** that the change implies: another place the same rule lives, a caller, a migration, a test, a doc?
- **Does it read as one change,** with commits that tell its story in order?

*Known as: taking a [broad view of the change](https://google.github.io/eng-practices/review/reviewer/navigate.html) before the details, from Google's code review guide.*

## 3. Check the details

Check, in this order, at the depth the zone calls for:

1. **The issue.** Each item on its checklist has evidence: a test, or a note that it was seen working. Nothing goes beyond the issue. An adoption has no issue, so its branch is checked against the steps of `adopt-kit` instead.
2. **The source.** A patch where the cause could be fixed is a P1.
3. **Correctness.** Logic, edges, failure paths, and the stack's known performance traps. For red work, also races and steps that fail halfway.
4. **Tests,** against [Testing](../../standards.md#testing), including how much testing the zone calls for.
5. **Security and data,** against [Security](../../standards.md#security). Permissions, input and output, secrets, personal data and migrations.
6. **Commits,** against [Commits](../../rules.md#commits).
7. **Records.** Comments explain why, documentation is updated, and nothing carries meta-commentary.
8. **Simplicity,** against [Code](../../standards.md#code). Dead code, a rule written in two places, and abstractions the change doesn't need.

After finding a P1, finish the review anyway. A half-finished review hides the rest.

## 4. Report

- **Write the report in the shape of the [review template](../../templates.md#review),** P1 first.
- **Teach in full.** Every finding says why it matters and the principle behind it, following [Teaching](../../collaboration.md#teaching).
- **A P1 goes to the human first.** The human chooses whether the builder fixes it and continues, or the approach is rethought. Nothing is fixed until then.
- **For an open pull request,** show the comments and wait for the human's yes before posting them.

## 5. Re-review

- **Review the fixes only,** in a new round.
- **New findings in a later round,** not caused by the fixes, mean the approach needs rethinking. Stop and hand the decision to the human, following [Stop and rethink](../../collaboration.md#stop-and-rethink-the-approach-may-be-wrong).
- **Once nothing blocking is left,** hand over to `open-pr`: no P1 or P2 open, every P3 fixed or declined with a reason, and every question answered.

## On GitHub

`<base>` is the base branch named in [`custom/about.md`](../../custom/about.md).

| Step | Command |
|---|---|
| The diff against the base | `git diff origin/<base>...<branch>` |
| The commits on the branch | `git log --oneline origin/<base>..<branch>` |
| An open pull request's diff | `gh pr diff <number>` |
| Post a review on a pull request | `gh pr review <number> --comment --body-file <file>` |
