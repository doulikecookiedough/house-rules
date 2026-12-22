# House rules

This kit sets out how work is done in this repository, by people and agents alike. Three parties work together: the human decides and merges, agents plan, build and review, and the repository holds everything between them, because it is the only party that remembers. Agents start here.

## At the start of every session

1. **Before any answer or write, whatever the request, read this file and the profiles,** most general first: [`profile.md`](profile.md), then `~/.house-rules/profile.md` if it exists, then the files in `custom/`, but only when `custom/about.md` names this repository, as its `origin` remote does, or its `upstream` remote in a fork. A `custom/` copied from another repository describes that one. Where they differ, the most specific wins.
2. **Before the first write, act on that check.** If `custom/about.md` is missing or names another repository, the kit isn't adopted here: say so, offer [`adopt-kit`](skills/adopt-kit/SKILL.md), and wait for the answer. If the human declines, carry on, say this repository has no risk zones, commit areas, checks or base branch of its own yet, and ask for the base branch when a step needs it.
3. **Before the first write, gather bearings** with [`gather-bearings`](skills/gather-bearings/SKILL.md). A message that picks up earlier work, such as "good morning", "where were we?" or "let's continue", asks for bearings too.

A request that only reads, such as explaining a rule, reviewing a file or answering a question, starts after step 1. Only reading means nothing is written, pushed or published: reading files, the history, issues and pull requests counts, and so do `git fetch` and a check that leaves the working tree as it found it. A request that's unclear starts in full. A session that only read ends with no handback, unless it leaves something the next session needs, such as a review or an open question. Then it gives the handback in the conversation and proposes recording what must last on the issue; that write waits for the human's yes, and doesn't bring back steps 2 and 3.

## How work flows

Each task follows its skill and matches its template, and each skill starts from what the one before it produced:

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
