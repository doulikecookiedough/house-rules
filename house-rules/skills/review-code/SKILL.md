---
name: review-code
description: Review a change independently against its issue and the house rules (a branch ready for its pull request, or an open pull request the human names) at the depth its risk zone calls for, then report findings by priority. Use when a build is ready for review, or when the human asks for a review.
---

# Review code

**Starts from:** a branch from [`implement-issue`](../implement-issue/SKILL.md) that is done apart from the review, an adoption branch from [`adopt-kit`](../adopt-kit/SKILL.md), or an open pull request the human names.
**Hands to:** [`open-pr`](../open-pr/SKILL.md) once nothing blocking is left, or back to the builder to answer the findings.

This skill reads and reports. It never changes the code: the builder fixes what the review finds.

1. **Start fresh.** The reviewer is a different agent from the builder: a new session, or a sub-agent given only the issue number and the branch, or for an adoption, the branch and `adopt-kit`. It reads the issue, the diff against the base, the code around the diff and the house rules, but never the builder's conversation or reasoning. Paired work is reviewed too.
2. **Read the change as a whole** before checking any line. Is it the right approach, or a workaround? Does it fit the codebase's patterns? Is anything missing that it implies, such as another place the same rule lives, a caller, a migration, a test or a doc? Does it read as one change, with commits that tell its story in order?
3. **Check the details,** at the depth the zone calls for:
   1. **The issue:** each checklist item has evidence, a test or a note that it was seen working, and nothing goes beyond the issue. An adoption is checked against the steps of `adopt-kit`.
   2. **The source:** a patch where the cause could be fixed is a P1.
   3. **Correctness:** logic, edges, failure paths and the stack's known performance traps, and for red work, races and steps that fail halfway. Remove each input, and change it between being read and being used, to see whether the result notices. Follow each changed function or rule into its callers and the flows that share its records, and check they still work.
   4. **Code, tests, security and data,** against [Standards](../../standards.md).
   5. **Commits,** against [Commits](../../rules.md#commits).
   6. **Records,** against [Writing](../../standards.md#writing): comments explain why, documentation is updated, quotations match their sources, and nothing carries meta-commentary.
   7. **Simplicity:** dead code, a rule written in two places, and abstractions the change doesn't need.

   After finding a P1, finish the review anyway. A half-finished review hides the rest.
4. **Report** in the shape of the [review template](../../templates.md#review), P1 first. Every finding says why it matters and the principle behind it. A P1 goes to the human before anything is fixed. On an open pull request, show the comments and wait for the human's yes before posting them.
5. **Review again after P1 and P2 fixes,** as [Reviews](../../rules.md#reviews) sets out. Once no P1 or P2 is open, every P3 is fixed or declined with a reason, every question is answered, and red work has had its second review, hand over to `open-pr`.

## On GitHub

`<base>` is the base branch named in `custom/about.md`. Diff from where the branch left the base with `git diff origin/<base>...<branch>`, with three dots, and post a review on a pull request with `gh pr review <number> --comment --body-file <file>`.
