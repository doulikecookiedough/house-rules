---
name: implement-issue
description: Build a ready issue on its own branch, one planned commit at a time, with tests and checks at each commit, working as closely with the human as the issue's zone requires, then hand over to review. Use when the human says to start work on an issue, or when review findings need answering.
---

# Implement issue

This skill builds a ready issue on a local branch, following the [guidelines](../README.md). It never opens a pull request or merges, and it pushes only fixes to a branch whose pull request is already open. Once the work is [done](#done) apart from the review, [`review-code`](../review-code/SKILL.md) takes over, run by a different agent.

## Build

1. **Check before starting:** the issue is [ready to build](../plan-work/SKILL.md#ready-to-build), though paired work can start sooner; everything it depends on has merged; and the working tree is clean.
2. **Plan the commits,** following [Commits](#commits): for each one, its area, its description, the files it touches and its test. Look for an existing pattern first. Any judgement call the issue leaves open goes at the top, with a recommendation, so one yes settles it and approves the plan. The issue's [zone](../README.md#zones) sets whether the plan waits for the human's yes, and a zone the human has lowered for this issue applies instead.
3. **Branch** from the freshly fetched base, or production for a [hotfix](../open-pr/SKILL.md#releasing), named `<topic>-<issue number>-<short description>`, where the topic is `feature`, `fix` or `chore`: for example, `feature-31-invoice-pdf-download`.
4. **Build one commit at a time,** never wide and split afterwards: the code and its test, built to [the bar](#the-bar); then the fast checks; then the commit, after a yes on the diff when the work is paired.
5. **Finish:** read the whole diff as one change, as `review-code` will. Check [Done](#done) apart from the review, running the full checks and ticking each item on the issue's checklist. Then hand over to `review-code`: delegated work goes straight on, without waiting for the human.

Throughout, watch for the reasons to [ask the human](../README.md#asking-the-human), the patch smell first. The plan is a forecast: when building changes it, say so. A change to what the work does goes into the issue's checklist with its reason, as [Changing an issue](../plan-work/SKILL.md#changing-an-issue) says, and anything beyond the issue is a reason to stop and ask. Red work found inside a lower zone raises the zone.

## Commits

- **One concern and one area per commit,** with its tests, leaving the code working, so any commit can be checked out, reverted or bisected on its own. The only edits outside its area are the follow-ons that keep every check passing, such as links to a moved file.
- **Two to four files is the aim, and five the limit.** More needs a reason, such as a move or a rename, given to the human before committing when paired, and in the pull request when delegated.
- **New work never starts on top of uncommitted work.** Commit it first, or discard it or set it aside with the human's agreement.
- **One line, `area: description (#issue)`,** with no body and no trailers. The description starts with a lowercase verb.
- **The area comes from the list in the repository's `AGENTS.md` or `CLAUDE.md`,** spelled as it is there. When none fits, check whether the commit should be split, then use the closest area that genuinely fits. A new area is only for a genuinely new part of the codebase: add it to the list in the commit that first uses it, and flag it to the human. There is no catch-all area.

```
models: validate the invoice total (#42)
views: show the uploaded logo on the settings page (#42)
```

## The bar

### Code

When two of these pull against each other, the earlier one wins:

1. **Correct and safe.** It does what the issue says, keeps data intact, and keeps out whoever isn't allowed in.
2. **Conventional and simple.** It follows the framework's way and the patterns already in the codebase.
3. **Clear.** Someone reading it cold understands it, in the domain's own words, and comments say why.
4. **Fast enough, as measured.** The stack's known traps, such as a database query for each row of a list, are bugs. Beyond those, only what a measurement shows is slow gets optimised.

- **Boring over clever.** Established tools over new ones, and plain code over metaprogramming. A new library needs a reason the established one can't meet.
- **The simplest thing that meets the issue,** with no options or general cases it doesn't need. Code the change makes unused is deleted in the same change.
- **Follow the existing pattern whole,** with its guards, failure handling and retries, even where it would be designed differently today. A part left out is named in a comment there, with why. If the pattern itself is the problem, fixing it is its own issue.
- **A rule lives in one place.** A fact about the domain, such as a limit or who may do what, is written once and used everywhere.
- **A record that can't be corrected later takes every value from one frozen copy,** so an amount printed beside a signature was read at the same moment as what was signed.
- **A gate, such as a readiness check, passes only on what it confirmed.** A missing or unreadable value fails it unless the issue says otherwise, and a test covers that case.
- **Share similar code the third time, not the first.** When the third time arrives inside an issue, the refactor comes first, in its own commit, and changes no behaviour.

### Testing

Checks run in three tiers, with the commands and time budgets in the repository's `AGENTS.md` or `CLAUDE.md`:

| Tier | Runs | Holds |
|---|---|---|
| **Fast** | before every commit | focused tests of the changed code, linters and formatters |
| **Full** | before a pull request, and in CI | every essential check, slow ones included, a security scanner and a dependency audit |
| **Extended** | on demand, on a schedule, or before a release | checks that are slow, costly or depend on outside services |

- **Every repository defines all three tiers,** even when they share a command. When a tier outgrows its budget, propose moving its slowest tests down a tier, never to hide a flaky one.
- **A test checks behaviour, not implementation,** faking only what is slow or outside its control, such as the network, the clock and outside services.
- **It has been seen to fail.** A bug fix starts with a test that reproduces the bug.
- **It covers the worst case:** zero, one, the limit and one past it, the empty state, the failure path, and the user who isn't allowed.

How much testing an issue needs follows its zone:

| Zone | Tests cover |
|---|---|
| **Every zone** | each checklist item that changes behaviour, and for a bug, the test that reproduced it |
| **Yellow and red** | each rule at its boundaries and each way it can refuse; for anything with states, each change it allows and each it must refuse |
| **Red** | also a step failing halfway, two requests arriving at once, and each role against each action; and the tests themselves, by breaking the code on purpose to see a test fail |

### Security

Work that touches security is red.

- **Access is denied by default** and checked on the server for every action, with a test for who is refused. A check that errors, or a service that doesn't answer, refuses access.
- **Anything guessable has limited attempts:** logins, password resets and one-time codes.
- **Secrets never appear in the code, logs, URLs, error messages or commits,** and a missing secret fails loudly when it is needed.
- **Personal data is collected only when needed, kept only as long as needed, and never logged.**
- **For web apps, the browser's protections are on:** HTTPS only, cookies that are secure and that scripts can't read, and a content security policy.
- **A security check is never silenced.** Code a scanner flags is restructured until the scanner can see it is safe.
- **An agent that updates a dependency,** such as to fix a failing scan, reads its release notes first.

## Done

Work is ready to merge when:

- [ ] every item on the issue's checklist is done and ticked
- [ ] the full checks pass
- [ ] a change that can be seen or run has been seen working, not only tested
- [ ] documentation that describes the changed behaviour is updated
- [ ] problems found beyond the issue are written up as issues, not fixed here
- [ ] nothing is left uncommitted
- [ ] the review's findings are resolved

## Answering a review

Findings are answered on the same branch, under the same rules, as [the priorities](../review-code/SKILL.md#priorities) set out for each. A question is answered, and an answer that shows a problem becomes a finding. A problem outside the change is proposed as an issue, through [`plan-work`](../plan-work/SKILL.md). Then check Done again and hand the fixes back to `review-code`. On an open pull request, push the fixes, and show any reply to a review comment to the human before posting it.

## More than one agent

- **One issue, one branch, one agent,** each with its own working copy and its own test database, coordinating through the repository, never through each other's conversations.
- **Branches run in parallel only when their issues touch different parts of the code.** Work on shared hot spots, such as the database schema, routing and dependency lockfiles, runs one branch at a time.
- **The branch that merges second updates from the base,** re-runs every check, and resolves any conflict.
- **Run no more agents than the human can review well.**

## On GitHub

Branch from the fetched base with `git switch --no-track -c <branch> origin/<base>`, where `<base>` is the base branch the repository's `AGENTS.md` or `CLAUDE.md` names, or production for a hotfix. `--no-track` stops the branch from treating the base as its upstream, so a later push can't land on the base by mistake. Tick a checklist item by editing the issue body with `gh issue edit <number> --body-file <file>`, so backticks and quotes reach GitHub unchanged.
