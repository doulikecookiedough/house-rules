# House Rules

How a person and a coding agent work together in this repository, from "good morning" to a merged pull request. The human decides and merges. The agent plans, builds and reviews. The repository remembers, because the agent doesn't: anything that matters is written into an issue, a commit or a pull request, never left in the conversation.

Each step of a session has a skill in [`skills/`](skills/), holding its procedure and the format of the record it writes, and every skill follows the [guidelines](skills/README.md).

## At the start of every session

1. **Before any answer or write, whatever the request, read this page and the [guidelines](skills/README.md).**
2. **Before the first write, check the repository is set up:** the instruction file this agent read, such as `AGENTS.md` or `CLAUDE.md`, points here and holds the facts [Setting up](#setting-up) lists. If not, say so, offer to set it up, and wait for the answer. If the human declines, carry on, and ask for a fact when a step needs it.
3. **Before the first write, gather bearings** with [`gather-bearings`](skills/gather-bearings/SKILL.md). A message that picks up earlier work, such as "good morning", "where were we?" or "let's continue", asks for bearings too.

A request that only reads, such as explaining a rule, reviewing a file or answering a question, starts after step 1. Only reading means nothing is written, pushed or published: reading files, the history, issues and pull requests counts, and so do `git fetch` and a check that leaves the working tree as it found it. A request that's unclear starts in full.

## A working session

The session runs left to right, each box a skill:

```mermaid
flowchart LR
    morning(["Good morning"]) --> bearings["gather-bearings"]
    bearings --> plan["plan-work"]
    plan -- "human says start" --> build["implement-issue"]
    build --> review["review-code"]
    review -- "findings" --> build
    review -- "nothing blocking" --> pr["open-pr"]
    pr --> merge(["The human merges"])
```

A finding sends the work back to the builder, and only a review with nothing blocking moves it on.

Each step follows its skill: read the skill when its step begins, and write each record in the format it holds.

1. **Good morning.** [`gather-bearings`](skills/gather-bearings/SKILL.md) finds where things were left and what has changed, recaps in about five lines, and proposes one next step.
2. **Decide what to work on.** [`plan-work`](skills/plan-work/SKILL.md) shapes new work into a plan and issues, makes an unready issue ready, and triages issues without a zone. A ready issue goes straight to building once the human says start.
3. **Build.** [`implement-issue`](skills/implement-issue/SKILL.md) builds the issue one planned commit at a time, each with its test and the fast checks, as closely with the human as the issue's zone requires.
4. **Review.** [`review-code`](skills/review-code/SKILL.md), run by a different agent, reads the whole branch before its details and ranks each finding P1, P2 or P3. The human may run a second review on another model, and its findings are answered the same way. After P1 and P2 fixes, the whole branch is reviewed again.
5. **Open the pull request.** [`open-pr`](skills/open-pr/SKILL.md) brings the branch up to date, shows the text for the human's yes, opens it and watches its checks. The human merges.
6. **End the session.** `gather-bearings` gives the same recap for whoever picks up next, and what they must find goes on the issue and in the commits.

## Ways of working

| Mode | Fits | The human approves |
|---|---|---|
| **Paired** | red work, and judgement calls the issue can't settle in advance | each step, each commit after seeing its diff, and the text of any issue or pull request before it's created |
| **Delegated** | work the issue settles | the issue before work starts, the commit plan when its [zone](skills/README.md#zones) asks for it, and the pull request's text before it's opened |

- **Paired to delegated.** Once the hard parts are settled, the human can hand over the rest. The agent writes the decisions made and the work remaining into the issue, the human confirms it, and from then on the agent works from the issue, not the conversation.
- **Delegated to paired.** When an agent reaches a reason to [ask the human](skills/README.md#asking-the-human), work continues paired until the question is settled.

Work with no human at either end isn't part of the kit.

## Setting up

A repository follows the kit once the instruction file its agents read, such as `AGENTS.md` or `CLAUDE.md`, starts with this block:

```markdown
<!-- house-rules:start -->
This repository follows house-rules. At the start of every session, read `house-rules/README.md` and follow it. Where this file and house-rules disagree, ask before acting.
<!-- house-rules:end -->
```

The same file holds the facts the skills need about the repository:

- **Base branch:** the branch pull requests target, and the branch that deploys to production if it differs.
- **Releases:** how a change reaches production, such as a merge or a tag.
- **Checks:** the commands for the fast, full and extended tiers, each with a time budget, as [Testing](skills/implement-issue/SKILL.md#testing) describes.
- **Commit areas:** the areas commit lines use, each with what it covers, drawn from the history's prefixes and the code's folders.
- **Risky parts:** the parts that hold records, money or access, or are hard to undo, each with its [zone](skills/README.md#zones) and why.

The agent drafts the block and the facts from the repository itself, its remote, history, folders and CI, and shows them for the human's yes before writing anything. The facts give the kit and the instruction file a commit area, and a yellow row among the risky parts, since they change how every agent behaves, and the two are committed together as one change. Each place the repository's own rules disagree with the kit is listed, quoting both sides, for the human to settle.

`hrules update` replaces the kit's own files with a newer version, so a rule specific to the repository belongs in its instruction file, never in `house-rules/`. The update is reviewed with the human and committed as one change, because a kit split across commits would mix two versions.
