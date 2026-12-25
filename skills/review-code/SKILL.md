---
name: review-code
description: Reviews a change independently against its issue and the house rules (a branch ready for its pull request, or an open pull request the human names) at the depth its risk zone calls for, then reports findings by priority. Use when a build is ready for review, when the human asks for a review, or when a repeated finding calls for a design review.
---

# Review code

This skill reviews a branch that is done apart from the review, or an open pull request the human names, following the [guidelines](../README.md). It reads and reports, and never changes the code: the builder answers the findings through [`implement-issue`](../implement-issue/SKILL.md#answering-a-review). Once nothing blocking is left, [`open-pr`](../open-pr/SKILL.md) takes over.

## Review

1. **Start fresh, every round.** The reviewer is a different agent from the builder: a new session, or a sub-agent. Its brief gives only the issue number, the branch and where the house rules are, and for a later round where the earlier rounds' reports are, never what they say or what to look for. It reads the issue, the diff against the base, the code around the diff and the guidelines, but never the builder's conversation or reasoning. Paired work is reviewed too.
2. **Read the change as a whole** before checking any line. Is it the right approach, or a workaround? Is anything missing that it implies, such as another place the same rule lives, a migration, a test or a doc? Do its commits tell its story in order?
3. **Check the details,** at the depth the zone calls for:
   1. **The issue:** each checklist item has evidence, a test or a note that it was seen working, or a reason it wasn't done, and nothing goes beyond the issue.
   2. **The source:** a patch where the cause could be fixed is a P1.
   3. **What the change touches:** follow each changed function or rule into its callers and the flows that share its records, and check they still work. Remove each input, and change it between being read and being used, to see whether the result notices. For red work, also check races and steps that fail halfway.
   4. **The bar and the commits,** against [the bar](../implement-issue/SKILL.md#the-bar) and [Commits](../implement-issue/SKILL.md#commits).
   5. **Records,** against [Records](../README.md#records): comments explain why, documentation is updated, and nothing carries meta-commentary.

   After finding a P1, finish the review anyway. A half-finished review hides the rest.
4. **In a later round, then check the earlier rounds.** Only once its own findings are drafted does the reviewer read the earlier rounds' reports, so they don't steer its pass. It checks off each earlier finding the branch now resolves, and marks each of its own findings that is a [repeat](#priorities) beside its priority.
5. **Report** in [the review's format](#the-review), P1 first. Every finding says why it matters and the principle behind it. A P1 goes to the human before anything is fixed. On an open pull request, show the comments and wait for the human's yes before posting them.
6. **Review again after P1 and P2 fixes,** as [Priorities](#priorities) sets out. Once no P1 or P2 is open, every P3 is fixed or declined with a reason, every question is answered, and red work has had its second review, hand over to `open-pr`.

## Priorities

| Priority | Means | For example | The builder |
|---|---|---|---|
| **P1** | Blocks the merge | wrong behaviour, a record lost or corrupted, a security hole, a checklist item not done, a patch where the cause can be fixed, a check weakened | stops and writes a [root-cause note](../implement-issue/SKILL.md#answering-a-review), and the human chooses among its options |
| **P2** | Fixed in this pull request | a real gap that does no harm yet: a missing boundary test, a misleading name, a rule written in two places | fixes it, or declines it only with the human's yes |
| **P3** | Optional | a small simplification, or a matter of taste | fixes it, or declines it with a reason |

- **A P1 names its failure.** It is one of the examples above, and it says what goes wrong because of it, how that happens, and for whom. A finding that can't is a P2 at most, however wrong it reads; text that reads wrong, such as a comment or an instruction, is a P1 only when following it would cause one of the examples.
- **A P1 is never quietly fixed.** The review runs to the end, the report leads with the P1, and the pull request records how it was resolved.
- **A repeat stops the loop.** A repeat is a new P1 or P2 about the same rule or flow as a P1 or P2 in an earlier round, wherever in the code it shows. Often it's a fix for an earlier finding that breaks another path the same rule governs. An earlier finding that is still open, or was declined, isn't a repeat, and is listed under Checked. The report marks a repeat, as in "(P1, repeats round 1)". The builder writes a [root-cause note](../implement-issue/SKILL.md#answering-a-review) and, before fixing anything or asking the human, has a fresh agent carry out [a design review](#a-design-review).
- **After P1 and P2 fixes, the whole branch is reviewed again at its new commit,** in a fresh round, since a fix can break what a round already passed. A P3 is fixed or declined with no further round.
- **Red work gets a second independent review,** ideally on a different model from the first, and keeps it when the human lowers its zone.
- **A problem that predates the change** becomes an issue, not a fix here. One that could lose a record or misdirect money goes to the human straight away.

## The review

For a branch, a review goes in the conversation and in a file outside the working copy, such as in the system's temporary folder, so a later round's brief can say where it is. On an open pull request, it goes as comments after the human's yes.

```markdown
## Review · <branch or pull request> at <commit> · round <n>

**Verdict:** <ready for a pull request, fix and re-review, a P1 for the human, a repeat for a root-cause note and a design review, or a design question for the human>

**Overall:** <the change as a whole: the approach, its fit, and anything missing>

**Findings:**
- **<label> (<P1, P2 or P3>):** <what is wrong>, at `<path:line>`
  - <why it matters, and the principle behind it>
  - <a suggested direction, not a patch>

**Checked:** <each checklist item, the tests, the commits, and in a later round, each earlier finding>

**Outside this change:** <each problem that predates the branch, proposed as an issue>
```

Findings come in priority order, then questions and praise. Each starts with a label: **issue** (something is wrong, P1 or P2), **suggestion** (a better way, P2 or P3), **nitpick** (taste, P3), **question** (the reviewer can't tell), or **praise** (a specific choice is right, and why). Nothing to report reads "None."

## A design review

When a repeat stops the loop, a fresh agent reviews the design rather than hunting for more bugs. Its brief is a later round's, as [Review](#review) sets out, plus where the root-cause note is, which it also reads only after its own pass. It asks whether the design is the right shape for the issue's goal and which of the note's options to recommend, and reports in [the review's format](#the-review) with a design question for the human as its verdict. Its recommendation completes the note, so the human answers one question.

## On GitHub

`<base>` is the base branch the project's `AGENTS.md` or `CLAUDE.md` names. Diff from where the branch left the base with `git diff origin/<base>...<branch>`, with three dots, and post a review on a pull request with `gh pr review <number> --comment --body-file <file>`.
