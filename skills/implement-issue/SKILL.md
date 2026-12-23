---
name: implement-issue
description: Build a ready issue on its own branch, one planned commit at a time, with tests and checks at each commit, working as closely with the human as the issue's zone requires, then hand over to review. Use when the human says to start work on an issue, or when review findings need answering.
---

# Implement issue

This skill builds a ready issue on a local branch, following the [guidelines](../README.md). It never opens a pull request or merges, and it pushes only fixes to a branch whose pull request is already open. Once the work is [done](#done) apart from the review, [`review-code`](../review-code/SKILL.md) takes over, run by a different agent.

## Build

1. **Check before starting:** the issue is [ready to build](../plan-work/SKILL.md#ready-to-build), though paired work can start sooner; everything it depends on has merged; and the working tree is clean.
2. **Plan the commits,** following [Commits](#commits): for each one, its area, its description, the files it touches and its test. Look for an existing pattern first. Any judgement call the issue leaves open goes at the top, with a recommendation, so one yes settles it and approves the plan. The issue's [zone](../README.md#zones) sets whether the plan waits for the human's yes, and a zone the human has lowered for this issue applies instead. For red work, the plan also lists each rule of the domain the change reads, such as who may do what, and where it lives, and a rule kept in more than one place is brought into one first, in its own commit, or the plan says why not.
3. **Branch** from the freshly fetched base, or production for a [hotfix](../open-pr/SKILL.md#releasing), named `<topic>-<issue number>-<short description>`, where the topic is `feature`, `fix` or `chore`: for example, `feature-31-invoice-pdf-download`.
4. **Build one commit at a time,** never wide and split afterwards: the code and its test, built to [the bar](#the-bar); then the fast checks; then the commit, after a yes on the diff when the work is paired.
5. **Finish:** read the whole diff as one change, as `review-code` will. Check [Done](#done) apart from the review, running the full checks and ticking each item on the issue's checklist.
6. **Hand over to review** with `review-code`, run by a different agent, straight away when the work is delegated. The work isn't done until it's reviewed: a change too small to seem worth a review still gets one, and the turn ends at the pull request's text, not at the last commit, or sooner, at a reason to ask the human.

Throughout, watch for the reasons to [ask the human](../README.md#asking-the-human), the patch smell first. The plan is a forecast: when building changes it, say so. An open question or a lasting decision goes on the issue's checklist, and anything else that surfaces while building goes in the pull request, as [Changing an issue](../plan-work/SKILL.md#changing-an-issue) says, and anything beyond the issue is a reason to stop and ask. Red work found inside a lower zone raises the zone.

## Commits

- **One concern and one area per commit,** with its tests, leaving the code working, so any commit can be checked out, reverted or bisected on its own. The only edits outside its area are the follow-ons that keep every check passing, such as links to a moved file.
- **Two to four files is the aim, and five the limit.** More needs a reason, such as a move or a rename, given to the human before committing when paired, and in the pull request when delegated.
- **On the issue's branch, commit each step as soon as its checks pass,** and in paired work once the human has approved its diff. Don't wait to be asked, even where a tool's default is to commit only on request. New work never starts on top of uncommitted work: commit it first, or discard it or set it aside with the human's agreement.
- **One line, `area: description (#issue)`,** with no body and no trailers. The description starts with a lowercase verb.
- **The area comes from the list in the project's `AGENTS.md` or `CLAUDE.md`,** spelled as it is there. When none fits, check whether the commit should be split, then use the closest area that genuinely fits. A new area is only for a genuinely new part of the codebase: add it to the list in the commit that first uses it, and flag it to the human. There is no catch-all area.

```
models: validate the invoice total (#42)
views: show the uploaded logo on the settings page (#42)
```

## The bar

Agents already write sound code, so the bar holds only what a capable agent still misses, each rule learned from a real failure.

### Code

- **Follow the existing pattern whole,** with its guards, failure handling and retries. A part left out is named in a comment there, with why.
- **A rule lives in one place.** A fact about the domain, such as a limit or who may do what, is written once and used everywhere, so a change to it can't miss a copy.
- **A record that can't be corrected later takes every value from one frozen copy,** so an amount printed beside a signature was read at the same moment as what was signed.
- **A gate, such as a readiness check, passes only on what it confirmed.** A missing or unreadable value fails it unless the issue says otherwise, and a test covers that case.
- **A scanner's finding is fixed by restructuring the code, never by silencing the scanner,** and work that touches security is red.

### Testing

- **A bug fix starts with a test that reproduces it,** seen to fail before the fix.
- **Tests cover the worst case,** not only the typical one: zero, one, the limit, the empty state, the failure path and the user who isn't allowed. Red work also covers a step failing halfway and two requests arriving at once.
- **Checks run in three tiers,** with the commands in the project's `AGENTS.md` or `CLAUDE.md`: fast checks before every commit, full checks before a pull request, and extended checks, the slow or costly ones, on demand.

## Done

Work is ready to merge when:

- [ ] every item on the issue's checklist is done and ticked, or the pull request says why not
- [ ] the full checks pass
- [ ] a change that can be seen or run has been seen working, not only tested
- [ ] documentation that describes the changed behaviour is updated
- [ ] problems found beyond the issue are written up as issues, not fixed here
- [ ] nothing is left uncommitted
- [ ] the review's findings are resolved

## Answering a review

Findings are answered on the same branch, under the same rules, as [the priorities](../review-code/SKILL.md#priorities) set out for each. A question is answered, and an answer that shows a problem becomes a finding. A problem outside the change is proposed as an issue, through [`plan-work`](../plan-work/SKILL.md). Then check Done again and hand the fixes back to `review-code`. On an open pull request, push the fixes, and show any reply to a review comment to the human before posting it.

A P1, or a P2 shaped like an earlier finding, takes a root-cause note before any code is written, because fixing the one place a rule broke leaves the others for the next round to find:

- **The rule that broke,** stated as what must always hold, such as "a cancelled invoice is never downloaded".
- **Every place that rule is enforced or assumed,** found by searching the code rather than recalled: its callers, its pages, and the paths beside the one that broke.
- **Why the structure allowed it,** such as a rule kept in several places, or a check made apart from what it guards.
- **The options, each with its cost:** the local fix, the structural fix, and rethinking the approach.

The note is the Found and Options of a [question for the human](../README.md#asking-the-human), with a recommendation, and the human chooses. The chosen fix covers every place the note lists, and the pull request names them.

When two review rounds in a row find a P1 or P2 about the same rule or flow, wherever in the code it shows, stop before fixing the second. Ask a fresh agent for a design review of the branch as it stands, given the issue, the branch, where the house rules are and the rounds' reports, and take its answer to the human with the root-cause note.

## More than one agent

- **One issue, one branch, one agent,** each with its own working copy and its own test database, coordinating through the repository, never through each other's conversations.
- **Branches run in parallel only when their issues touch different parts of the code.** Work on shared hot spots, such as the database schema, routing and dependency lockfiles, runs one branch at a time.
- **The branch that merges second updates from the base,** re-runs every check, and resolves any conflict.
- **Run no more agents than the human can review well.**

## On GitHub

Branch from the fetched base with `git switch --no-track -c <branch> origin/<base>`, where `<base>` is the base branch the project's `AGENTS.md` or `CLAUDE.md` names, or production for a hotfix. `--no-track` stops the branch from treating the base as its upstream, so a later push can't land on the base by mistake. Tick a checklist item by editing the issue body with `gh issue edit <number> --body-file <file>`, so backticks and quotes reach GitHub unchanged.
