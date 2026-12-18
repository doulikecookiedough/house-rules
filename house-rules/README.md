# House rules

This kit sets out how work is done in this repository, by people and agents alike. Agents start here.

## At the start of every session

A request that only reads skips steps 2 and 5 until work is about to write, as [A request that only reads](#a-request-that-only-reads) explains.

1. Read this file.
2. Check that the kit is adopted here: `custom/about.md` exists and names this repository, as its `origin` remote does, or its `upstream` remote in a fork.
   - **If it doesn't,** say the kit isn't adopted here, offer [`adopt-kit`](skills/adopt-kit/SKILL.md) to set it up first, and wait for the human's answer before any other work.
     - **Say why it helps:** the agent learns this repository's own risk zones, commit areas, checks and base branch once, instead of asking about each as it goes.
   - **If the human declines,** carry on. Say this repository has no risk zones, commit areas, checks or base branch of its own yet, and ask for the base branch when a step needs it.
3. Read the profiles, most general first:
   1. `profiles/default.md`;
   2. `~/.house-rules/profile.md`, if it exists;
   3. anything in `custom/`, but only when `custom/about.md` names this repository, the same check as step 2. A `custom/` copied from another repository describes that one.

   Where they differ, the most specific wins. `custom/` holds this repository's own files on top of the shared kit, and an update to the kit never touches it.

   *Known as: an overlay. Drupal keeps a site's own modules in `custom/` beside the shared ones in `contrib/` for the same reason: an update replaces what is shared and leaves what is the site's own.*
4. Read `collaboration.md`.
5. Gather bearings with [`gather-bearings`](skills/gather-bearings/SKILL.md).

Everything else is read when a task needs it.

### A request that only reads

When the human's request only reads, such as explaining a rule, reviewing a file or answering a question, it starts as soon as steps 1, 3 and 4 are done. Steps 2 and 5 wait until work is about to write, such as a build, a commit or anything published, or until the human asks for bearings. A message that picks up earlier work, such as "good morning", "where were we?" or "let's continue", asks for bearings. A session that only read ends with no handback, unless it leaves something the next session needs, such as a review or an open question. Writing that handback doesn't bring back steps 2 and 5.

Only reading means nothing is written, pushed or published. Reading files, the history, an issue or a pull request counts as reading. So does `git fetch`, which changes nothing in the working copy, and so does running a check that changes no tracked file. A request that's unclear starts in full.

*Known as: lazy initialization. The costly setup runs on first use, not at start-up, so a request that never writes never pays for it.*

## How work flows

Each skill starts from what the one before it produced.

```mermaid
flowchart TD
    idea(["New work, described by the human"]) --> plan["plan-work"]
    existing(["An existing issue"]) --> triage["triage-issues"]
    copied(["A repository the kit was just copied into"]) --> adopt["adopt-kit"]
    adopt --> review
    triage -- "needs shaping" --> plan
    plan -- "plan approved" --> write["write-issue"]
    write -- "human says start" --> implement["implement-issue"]
    triage -- "ready, human says start" --> implement
    implement --> review["review-code"]
    review --> pr["open-pr"]
    pr --> merge(["The human reviews and merges"])
```

An adoption goes through review like any change, and once it's merged, `triage-issues` takes the open issues without a zone. Small work takes the same path, quickly: a one-slice plan and its issue are approved together.

### Example: new work

1. **"Customers should be able to download an invoice as a PDF."** `plan-work` reads the invoice code and proposes a plan with two slices, both yellow.
2. **"Approved."** `write-issue` shows a parent issue and two slice issues. One yes creates them as #30, #31 and #32.
3. **"Start on #31."** `implement-issue` proposes a commit plan. The issue is yellow, so the human approves the plan before building starts.
4. `review-code` reviews the branch, `open-pr` opens the pull request, and the human reviews and merges it.

### Example: an existing issue

1. **"Triage the open issues."** `triage-issues` shows a table of twelve issues, each with a zone, a verdict and any gaps. One yes labels them and leaves a triage note on each.
2. **"Let's do #18."** Its verdict was "needs work", because it has no checklist. `plan-work` starts from #18 and fills the gap with the human, and `write-issue` updates #18 in place once the human approves the new text.
3. From there, the work continues as in the first example, from step 3.

## I need to…

| I need to… | Read |
|---|---|
| Adopt the kit in a repository it was copied into | [`adopt-kit`](skills/adopt-kit/SKILL.md) |
| Update the kit to a newer version | [Updating the kit](skills/adopt-kit/SKILL.md#updating-the-kit) |
| Plan new work | [`plan-work`](skills/plan-work/SKILL.md) |
| Triage existing issues, one or all | [`triage-issues`](skills/triage-issues/SKILL.md) |
| Write an issue | [`write-issue`](skills/write-issue/SKILL.md) |
| Lay out an issue, plan, review, pull request or handback so it can be scanned | [Writing](standards/writing.md) |
| Check an issue is ready to build | [Ready to build](templates/issue.md#ready-to-build) |
| Change an issue | [Changing an issue](templates/issue.md#changing-an-issue) |
| Build an issue | [`implement-issue`](skills/implement-issue/SKILL.md) |
| Know when work is done | [Done](rules/done.md) |
| Write code: what matters, in order | [Code](standards/code.md) |
| Reuse a pattern, refactor, or name something | [Reuse or refactor](standards/code.md#reuse-or-refactor) and [Names](standards/code.md#names) |
| Keep code safe | [Security](standards/security.md) |
| Write tests, or decide which checks to run | [Testing](standards/testing.md) and [this repository's checks](custom/checks.md) |
| Review a branch or a pull request | [`review-code`](skills/review-code/SKILL.md) |
| Label and rank a review finding | [Labels](templates/review.md#labels) and [priorities](templates/review.md#priorities) |
| Answer a review | [Answering a review](skills/implement-issue/SKILL.md#answering-a-review) |
| Open a pull request | [`open-pr`](skills/open-pr/SKILL.md) |
| Find the base branch, or this repository's name | [About this repository](custom/about.md) |
| Commit | [Commits](rules/commits.md) and [this repository's commit areas](custom/commit-areas.md) |
| Decide or change an issue's risk zone | [Risk](rules/risk.md) and [this repository's risk zones](custom/risk-zones.md) |
| Know what needs the human's approval | [Approvals](profiles/default.md#approvals) |
| Choose a model and effort | [Models](profiles/default.md#models) |
| Decide whether to stop and ask | [Handing decisions back](collaboration.md#handing-decisions-back) |
| Ask the human a question | [How to ask](collaboration.md#how-to-ask) |
| Explain a race condition, a workflow, a lifecycle or a structure | [Diagrams](standards/diagrams.md) |
| Explain a concept | [Teaching](collaboration.md#teaching), then the concepts ledger at `~/.house-rules/ledger.md` |
| Switch between paired and delegated work | [Ways of working](collaboration.md#ways-of-working) |
| Work alongside other agents | [More than one agent](collaboration.md#more-than-one-agent) |
| End a session | Leave a [handback](templates/handback.md) |

If a task isn't listed, stop and ask, following [Handing decisions back](collaboration.md#handing-decisions-back).

## What's here

```
house-rules/
├── README.md          where to start, and where to look
├── collaboration.md   how the human, agents and the codebase work together
├── profiles/          how the human likes to work
├── rules/             rules for everyone who works in the repository
├── skills/            step-by-step procedures, one folder per task
├── standards/         the quality bar for what gets written
├── templates/         the shape of what agents write
└── custom/            this repository's own additions, which take precedence
```

When a file is added to the kit, the next commit adds its row to the table above.

Skills refer to each other by name. Inside `skills/`, each skill's Starts from and Hands to lines link to the skills next to it in the chain, and the commit that adds a skill links it from those neighbours. Everywhere else, a skill is named but not linked, and this file is the index.
