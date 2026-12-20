# House rules

This kit sets out how work is done in this repository, by people and agents alike. Three parties work together: the human decides and merges, agents plan, build and review, and the repository holds everything between them, because it is the only party that remembers. Agents start here.

## Five principles

Everything else in the kit follows from these.

1. **Risk decides how much the human approves.** Every issue has a zone, green, yellow or red, and the zone sets whether the human approves each commit, only the plan, or only the result, as [Zones](rules.md#zones) sets out.
   *Known as: levels of driving automation. Paired work is like a car that helps while the driver supervises every moment; delegated work is like one that drives and hands back control when it meets something it can't handle.*
2. **Write it down.** An agent remembers nothing between sessions, so the issue body holds the current truth, and the commits and the pull request tell how the work got there. A decision made in conversation is recorded before it is acted on.
   *Known as: stateless processes with a shared store, the pattern that lets web servers scale behind one database.*
3. **Small, checked steps.** Work moves one commit at a time, each with its tests, and a second agent reviews the whole change before it goes to the human.
   *Known as: maker-checker, or separation of duties.*
4. **The human owns what can't be undone.** Agents never merge, [release](rules.md#releases) or approve their own work, and anything that reaches other people waits for a yes.
   *Known as: one-way and two-way doors. A decision that can be walked back is cheap to delegate; one that can't gets a human.*
5. **Read freely, and orient before writing.** Reading costs nothing, so a request that only reads starts at once. A session gathers its bearings before its first write.
   *Known as: lazy initialization. The costly setup runs on first use, so a request that never writes never pays for it.*

## At the start of every session

1. **Read this file and the profiles,** most general first: [`profile.md`](profile.md), then `~/.house-rules/profile.md` if it exists, then the files in `custom/`, but only when `custom/about.md` names this repository, as its `origin` remote does, or its `upstream` remote in a fork. A `custom/` copied from another repository describes that one. Where they differ, the most specific wins.
2. **Before the first write, act on that check.** If `custom/about.md` is missing or names another repository, the kit isn't adopted here: say so, offer [`adopt-kit`](skills/adopt-kit/SKILL.md), and wait for the answer. If the human declines, carry on, say this repository has no risk zones, commit areas, checks or base branch of its own yet, and ask for the base branch when a step needs it.
3. **Before the first write, gather bearings** with [`gather-bearings`](skills/gather-bearings/SKILL.md). A message that picks up earlier work, such as "good morning", "where were we?" or "let's continue", asks for bearings too.

A request that only reads, such as explaining a rule, reviewing a file or answering a question, starts after step 1. Only reading means nothing is written, pushed or published: reading files, the history, issues and pull requests counts, and so do `git fetch` and a check that leaves the working tree as it found it. A request that's unclear starts in full. A session that only read ends with no handback, unless it leaves something the next session needs, such as a review or an open question. Then it gives the handback in the conversation and proposes recording what must last on the issue; that write waits for the human's yes, and doesn't bring back steps 2 and 3.

## How work flows

Each skill starts from what the one before it produced:

```mermaid
flowchart LR
    work(["New work, or an issue"]) --> plan["plan-work"]
    plan -- "human says start" --> build["implement-issue"]
    build --> review["review-code"]
    review -- "findings" --> build
    review -- "nothing blocking" --> pr["open-pr"]
    pr --> merge(["The human merges"])
```

[`plan-work`](skills/plan-work/SKILL.md) shapes new work into a plan, and the approved plan into issues. It also triages issues that have no zone, and an issue that is already ready goes straight to [`implement-issue`](skills/implement-issue/SKILL.md), then [`review-code`](skills/review-code/SKILL.md) and [`open-pr`](skills/open-pr/SKILL.md). [`adopt-kit`](skills/adopt-kit/SKILL.md) sets the kit up in a new repository, and its branch goes through review like any other change.

## Ways of working

| Mode | Fits |
|---|---|
| **Paired** | red work, and judgement calls the issue can't settle in advance |
| **Delegated** | work the issue settles |

What the human approves in each is set by [Zones](rules.md#zones) and the [profile](profile.md#approvals).

- **Paired to delegated.** Once the hard parts are settled, the human can hand over the rest. The agent writes the decisions made and the work remaining into the issue, the human confirms it, and from then on the agent works from the issue, not the conversation.
- **Delegated to paired.** When an agent reaches a reason to [stop and ask](rules.md#stop-and-ask), work continues paired until the question is settled.

Work with no human at either end isn't part of the kit.

## The agreement

**The human can expect an agent to:**

- gather bearings before a session's first write, and end with a [handback](templates.md#handback) when a session leaves something for the next one, keeping what lasts in the issue, the commits or the pull request;
- follow the skill for the task, and match its template;
- [stop and ask](rules.md#stop-and-ask) when the approach may be wrong or the decision isn't its own;
- never merge, [release](rules.md#releases), or approve its own work.

**An agent can expect the human to:**

- give it an issue that is ready before delegated work starts;
- answer when it stops to ask;
- review the pull request against the issue;
- change the house rules through a pull request, never mid-task in conversation.

## What's here

```
house-rules/
├── README.md      this file: the principles, the flow and the agreement
├── profile.md     how the human likes to work
├── rules.md       zones, issues, commits, reviews, done, releases, and when to stop and ask
├── standards.md   the bar for code, tests, security, writing and diagrams
├── templates.md   the shape of issues, plans, pull requests, reviews and handbacks
├── skills/        one procedure for each step of the flow
└── custom/        this repository's own files, which take precedence
```

An update to the kit replaces everything here except `custom/`, which belongs to the repository, as [Updating the kit](skills/adopt-kit/SKILL.md#updating-the-kit) describes. The kit itself lives at [github.com/doulikecookiedough/house-rules](https://github.com/doulikecookiedough/house-rules), where a change to it is proposed. The kit holds only what a capable agent wouldn't do without being told, so ordinary good practice is left to the agent, and a decision neither settles is a reason to stop and ask.
