# House Rules

House Rules is a set of conventions for working with a coding agent, from "good morning" to a merged pull request: this page, and five skills that show how the agent answers at each step. The human decides and merges. The agent plans, builds and reviews. The repository remembers, because the agent doesn't: anything that matters is written into an issue, a commit or a pull request, never left in the conversation.

Every piece of work gets a risk zone that decides how much the human approves. Each step of a session has a skill in [`skills/`](skills/), holding its procedure and the format of the record it writes, and every skill follows the [guidelines](skills/README.md). It works with any agent that reads an instruction file, such as `AGENTS.md` or `CLAUDE.md`. To start using it, see [Getting started](#getting-started).

## At the start of every session

1. **Before any answer or write, whatever the request, read this page and the [guidelines](skills/README.md).**
2. **Before the first write, check the project's facts:** the instruction file this agent read in the project, such as `AGENTS.md` or `CLAUDE.md`, holds the facts [A project's facts](#a-projects-facts) lists. If not, say so, offer to draft them, and wait for the answer. If the human declines, carry on, and ask for a fact when a step needs it. Where the project's instruction file and the house rules disagree, ask before acting.
3. **Before the first write, gather bearings** with [`gather-bearings`](skills/gather-bearings/SKILL.md). A message that picks up earlier work, such as "good morning", "where were we?" or "let's continue", asks for bearings too.

A request that only reads, such as explaining a rule, reviewing a file or answering a question, starts after step 1. Only reading means nothing is written, pushed or published: reading files, the history, issues and pull requests counts, and so do `git fetch` and a check that leaves the working tree as it found it. A request that's unclear starts in full.

## A working session

The session runs top to bottom, each box a skill:

```mermaid
flowchart TD
    morning(["Good morning"]) --> bearings["gather-bearings"]
    bearings --> plan["plan-work"]
    plan -- "human says start" --> build["implement-issue"]
    build --> review["review-code"]
    review -- "findings" --> build
    review -- "nothing blocking" --> pr["open-pr"]
    pr --> merge(["The human merges"])
```

A finding sends the work back to the builder, and only a review with nothing blocking moves it on.

Each step follows its skill: read the skill when its step begins, and write each record in the format it holds. Every zone follows the same steps, from the branch to the pull request: the zone sets what waits for the human, and red adds steps, but no zone skips one.

1. **Good morning.** [`gather-bearings`](skills/gather-bearings/SKILL.md) finds where things were left and what has changed, recaps in about five lines, and proposes one next step.
2. **Decide what to work on.** [`plan-work`](skills/plan-work/SKILL.md) shapes new work into a plan and issues, makes an unready issue ready, and triages issues without a zone. A ready issue goes straight to building once the human says start.
3. **Build.** [`implement-issue`](skills/implement-issue/SKILL.md) builds the issue one planned commit at a time, each with its test and the fast checks, as closely with the human as the issue's zone requires.
4. **Review.** [`review-code`](skills/review-code/SKILL.md), run by a different agent, reads the whole branch before its details and ranks each finding P1, P2 or P3. Red work gets a second review, ideally on another model, and the human may ask for one on any work; its findings are answered the same way. After P1 and P2 fixes, the whole branch is reviewed again.
5. **Open the pull request.** [`open-pr`](skills/open-pr/SKILL.md) brings the branch up to date, shows the text for the human's yes, opens it and watches its checks. The human merges.
6. **End the session.** `gather-bearings` gives the same recap for whoever picks up next, and what they must find goes on the issue and in the commits.

## Ways of working

| Mode | Fits | The human approves |
|---|---|---|
| **Paired** | red work, and judgement calls the issue can't settle in advance | each step, each commit after seeing its diff, and the text of any issue or pull request before it's created |
| **Delegated** | work the issue settles | the issue before work starts, the commit plan when its [zone](skills/README.md#zones) asks for it, and the pull request's text before it's opened |

- **Paired to delegated.** Once the hard parts are settled, the human can hand over the rest. The agent writes the decisions made and the work remaining into the issue, the human confirms it, and from then on the agent works from the issue, not the conversation.
- **Delegated to paired.** When an agent reaches a reason to [ask the human](skills/README.md#asking-the-human), work continues paired until the question is settled.

Work with no human at either end isn't part of House Rules.

## A project's facts

A project writes down the facts the skills need about it, in the instruction file its agents read, such as `AGENTS.md` or `CLAUDE.md`:

- **Base branch:** the branch pull requests target, and the branch that deploys to production if it differs.
- **Releases:** how a change reaches production, such as a merge or a tag.
- **Checks:** the commands for the fast, full and extended tiers, each with a time budget.
- **Commit areas:** the areas commit lines use, each with what it covers, drawn from the history's prefixes and the code's folders.
- **Risky parts:** the parts that hold records, money or access, or are hard to undo, each with its [zone](skills/README.md#zones) and why.

The agent drafts them from the project itself, its remote, history, folders and CI, and shows them for the human's yes before writing anything, and the human commits them. Each place the project's own rules disagree with the house rules is listed, quoting both sides, for the human to settle. The instruction file is itself one of the risky parts, at least yellow, since it sets every zone. A rule specific to the project belongs in its instruction file, never in the house rules.

## Getting started

House Rules needs:
- an agent that reads an instruction file, such as `AGENTS.md` or `CLAUDE.md`;
- `git`, and a clone of this repository;
- a host for issues and pull requests. Each skill's "On GitHub" section gives the commands for GitHub, through its CLI, `gh`, signed in. On another host, such as GitLab, the project's instruction file names the host and its commands, and the agent uses those instead.

Clone House Rules once:

```sh
git clone https://github.com/doulikecookiedough/house-rules.git ~/house-rules
```

Then tell your agent to read it, once in your user-level instructions, such as `~/.claude/CLAUDE.md` for Claude Code or `~/.codex/AGENTS.md` for Codex, or at the start of a session:

> At the start of every session, read the house rules at ~/house-rules/README.md and follow them.

An agent told only to use the house rules skips them when a request looks simple, so the sentence names the page and when to read it.

The first time in a project, the agent offers to write down the project's facts, as [A project's facts](#a-projects-facts) lists, and you commit them. A teammate or a cloud agent without your clone still has those facts, and gets the house rules by cloning them too.

Your agent reads the clone from outside the project, so give it read access when it first asks, or add the clone to the directories it may read, such as `permissions.additionalDirectories` in Claude Code's settings. To update the house rules, run `git pull` in the clone.

## Five principles

Everything else in House Rules follows from these.

1. **Risk decides how much the human approves.** Every issue has a zone, green, yellow or red, and the zone sets whether the human approves each commit, only the plan, or only the result, as [Zones](skills/README.md#zones) sets out.
   *Known as: levels of driving automation. Paired work is like a car that helps while the driver supervises every moment; delegated work is like one that drives and hands back control when it meets something it can't handle.*
2. **Write it down.** An agent remembers nothing between sessions, so the issue's checklist holds the work as it stands now, and the commits and the pull request tell how the work got there. A decision made in conversation is recorded before it is acted on.
   *Known as: stateless processes with a shared store, the pattern that lets web servers scale behind one database.*
3. **Small, checked steps.** Work moves one commit at a time, each with its tests, and a second agent reviews the whole change before it goes to the human.
   *Known as: maker-checker, or separation of duties.*
4. **The human owns what can't be undone.** Agents never merge, [release](skills/open-pr/SKILL.md#releasing) or approve their own work, and anything that reaches other people waits for a yes.
   *Known as: one-way and two-way doors. A decision that can be walked back is cheap to delegate; one that can't gets a human.*
5. **Read freely, and orient before writing.** Reading costs nothing, so a request that only reads starts at once. A session gathers its bearings before its first write.
   *Known as: lazy initialization. The costly setup runs on first use, so a request that never writes never pays for it.*

## What it builds on

House Rules adds a few choices to standards agents already follow. A project's facts go in the instruction file its agents read, such as [`AGENTS.md`](https://agents.md), each skill is written in the [Agent Skills](https://agentskills.io) format, and a review labels its findings the way [Conventional Comments](https://conventionalcomments.org) does. What House Rules adds is risk zones that decide how much the human approves, an independent review ranked P1 to P3, and the formats of the records an agent writes.

## License

House Rules is licensed under [MIT No Attribution](LICENSE): anyone may use, change and share it, and needs no notice to do so.
