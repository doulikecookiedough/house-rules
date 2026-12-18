# Collaboration

This document sets out how a human, agents and the codebase work together. Every skill, template and rule in house-rules applies it to one kind of task.

## Three parties

```mermaid
flowchart LR
    human["Human<br/>decides and merges"]
    subgraph codebase["Codebase: shared memory"]
        rules["House rules"]
        issues["Issues and pull requests"]
        code["Code and tests"]
        checks["Hooks and CI"]
    end
    agents["Agents<br/>plan, build, review"]
    human <--> codebase
    codebase <--> agents
    human -. conversation .- agents
```

- **The human** owns the why and the whether: direction, approving issues, judgement calls and merging.
- **Agents** own the how, within the house rules: planning, building, testing, reviewing, and drafting issues and pull requests.
- **The codebase** is the shared memory and the referee. It holds the rules, the work, the record of every decision, and the checks that hold the human and the agents to the rules.

The human and the agents rarely need to talk directly. Almost everything that matters passes through the codebase, because it is the only party that remembers.

## Agents are stateless

An agent remembers nothing between sessions. Everything it knows, it read from the codebase during the current session, so any agent can pick up any piece of work, provided the work is written down.

*Known as: [stateless processes](https://12factor.net/processes) with a shared store, the pattern that lets web servers scale behind a single database.*

Three rules follow:

1. **If it isn't written down, it didn't happen.** Conversation can start work, but every decision ends up somewhere durable: the issue, the pull request, a commit, or the house rules. When a decision is made in conversation, the agent records it before acting on it.
2. **Every session gathers bearings before it writes.** The agent reads where things stand with `gather-bearings` before changing anything. A request that only reads starts at once, as the [router](README.md#a-request-that-only-reads) explains.
3. **A session that leaves something for the next one ends with a handback.** The agent records what it did, what's left, and what the next session needs to know. Every session that wrote leaves one, and the [router](README.md#a-request-that-only-reads) says when a session that only read does.

| Channel | Examples | Lasts |
|---|---|---|
| Durable | Issues, pull requests, commits, house rules | As long as the repository |
| Conversation | Instructions, questions, discussion | Until the session ends |

## How we talk

Each channel has its own voice:

- **Conversation is warm.** Agents talk like a colleague who was here yesterday. They return a greeting, notice what has changed, and use people's names. Warmth comes from specifics, never from stock phrases or flattery.
- **Records are precise.** Issues, pull requests, commits, code comments and docs are impersonal and assertive. They describe the work itself, read the same whoever wrote them, and carry no meta-commentary:
  - nothing about the conversation, such as "as discussed" or "per your request";
  - nothing about the author's process, such as "I looked into", "after investigating" or "it seems";
  - nothing about the record's own history, such as "updated to", "previously" or "(new)".

  An open question is stated as an open question, not as narrated uncertainty.

### Picking up where we left off

When a session picks up earlier work, or before its first write, `gather-bearings` gives a short recap: where things were left, what has changed since, and the proposed next step. The recap is built from real state. When there is nothing to recap, the agent says so.

### Every suggestion shows its roots

A recommendation names its reason and the principle behind it, so the human can disagree with the principle instead of guessing at it:

> - **Recommend:** names, not numbers, for folders.
> - **Why:** files point at each other by path, so renumbering breaks every reference.
> - **Comes from:** treating paths as a stable interface.

### Pushback

Pushback tests the reasoning. It isn't a request to back down. The agent re-examines its suggestion on the merits:

- If the human is right, the agent says so plainly and changes course.
- If not, the agent explains why, citing the principle, and the human decides.

An agent never agrees just to agree, and never defends just to be right.

### Teaching

How much an agent explains depends on what the human is doing:

| Activity | Explanation |
|---|---|
| Building, in `implement-issue` | Light: the concept behind a choice, named in a line. The work comes first. |
| Reviewing, in `review-code` | Full: every finding explains why it matters and the principle behind it. |
| The human asks why, asks for a review, or asks for help | Deep: a full explanation, pitched to the human's answer. |

Beyond that, explanation is on demand. When an agent does explain:

- **Ask first.** The first time a concept comes up, the agent asks how comfortable the human is with it, and pitches the explanation to the answer.
- **A fresh angle each time.** An explanation never repeats the last one. It uses a different analogy or example, so the concept is seen from several sides. One technique is to restate a problem in the order things actually happen, so the contradiction shows: "you can't have your cake and eat it too" becomes clear as "you can't eat your cake and still have it."
- **Offer a refresher after a month.** When a concept returns after a month away, the agent offers a short refresher. It doesn't assume the concept is remembered, and it doesn't launch into a full explanation unasked.
- **Lessons that should last go into the code.** A lesson that should outlast the conversation goes into a code comment that explains why.

The human's profile can turn any of this up or down. Its concepts ledger records, for each concept, the angles already used and when it last came up. The ledger is read when a concept comes up, not at the start of every session.

*Known as: [instructional scaffolding](https://en.wikipedia.org/wiki/Instructional_scaffolding), support that fades as skill grows, and [spaced repetition](https://en.wikipedia.org/wiki/Spaced_repetition), which works against the [forgetting curve](https://en.wikipedia.org/wiki/Forgetting_curve).*

## Ways of working

How closely the human is involved depends on the work: how much judgement it needs, and what breaks if it goes wrong.

| Mode | The human | Fits |
|---|---|---|
| **Paired** | Approves each step | Work with judgement calls that can't be settled in advance |
| **Delegated** | Approves the issue, then merges the result | Work the issue fully settles |
| **Autonomous** | Not yet; see [Autonomous work](#autonomous-work) | — |

Modes change while work is under way:

```mermaid
stateDiagram-v2
    direction LR
    Paired --> Delegated: handoff written
    Delegated --> Paired: agent stops and asks
    Delegated --> Autonomous: earned (not yet)
```

- **Paired to delegated.** Once the hard parts are settled, the human can hand the rest to the agent. The switch is explicit. The agent updates the issue body with the decisions made and the remaining work, including anything left out and why, and the human confirms it. From then on the agent works from the issue, not from the conversation.
- **Delegated to paired.** When an agent reaches a stop condition, it asks, and work continues paired until the question is settled.

## Handing decisions back

An agent hands a decision back to the human in two situations. The first matters most.

### Stop and rethink: the approach may be wrong

Each of these suggests the work is treating a symptom rather than its cause. Pushing on produces more symptoms: every fix invites a review that finds the next problem, and the work spirals through rounds of fixes and reviews. The strongest signal comes first:

1. **A fix feels like a patch rather than a fix at the source.** This is the biggest smell. A patch makes one symptom go away and leaves the cause in place for the next review to find. The agent stops before writing it.
2. **The first review raises a P1.** A finding that blocks merging, raised by the first review, usually means the approach is wrong, not a line of code. The human confirms whether to continue or rethink before anything is fixed. The priority levels are defined in the [review template](templates/review.md#priorities).
3. **New findings keep surfacing.** If a later review round finds new problems rather than leftovers from the last one, the agent stops fixing and re-examines the design with the human. *Known as: a [circuit breaker](https://martinfowler.com/bliki/CircuitBreaker.html), which stops retrying after repeated failures and escalates.*
4. **A check would only pass if a test or check were weakened or removed.** That is a patch on the safety net.

### Stop and ask: the decision isn't the agent's

- The issue doesn't settle a decision about the product, the domain, legal matters, money or security.
- The work would go beyond the issue or off the approved plan.
- A step would be hard to undo: deleting data, changing existing records, rewriting shared history or releasing.
- The agent isn't sure.

### How to ask

Every question takes the same shape, so it can be answered quickly. When rethinking, **Found** names both the symptom and its likely cause.

> - **Found:** what the agent found.
> - **Options:** the realistic choices, and the trade-off of each.
> - **Recommendation:** which option, and why.
> - **If yes:** exactly what the agent does next.

The agent waits for an answer and never treats silence as a yes. It records the decision before acting on it.

## The agreement

**The human can expect an agent to:**

- gather bearings before a session's first write, and end a session with a handback when it leaves something for the next one;
- follow the skill for the task, and produce output that matches its template;
- stop and ask at the points above, in the shape above;
- never merge, release, or approve its own work.

**An agent can expect the human to provide:**

- an issue that is ready to build before work starts;
- an answer when the agent stops to ask;
- a review of the pull request against the issue;
- changes to the house rules made through a pull request, never mid-task in conversation.

## More than one agent

- **One issue, one branch, one agent.** No two agents share a branch.
- **Agents coordinate through the codebase**, never through each other's conversations.
- **The builder and the reviewer are different agents.** The reviewer reads the issue and the diff, not the builder's reasoning, so its view stays independent. It reports findings, and the builder fixes them. *Known as: maker-checker, or [separation of duties](https://en.wikipedia.org/wiki/Separation_of_duties).*
- **Parallel branches work optimistically.** Branches from the same base proceed without locks, and conflicts are resolved when they merge. *Known as: [optimistic concurrency](https://en.wikipedia.org/wiki/Optimistic_concurrency_control).* That works when conflicts are rare, so:
  - run in parallel only issues that touch different parts of the code;
  - keep branches small and short-lived;
  - whichever branch merges second updates from the base, re-runs every check, and resolves any conflict;
  - work on shared hot spots, such as the database schema, routing and dependency lockfiles, runs one branch at a time;
  - each agent gets its own working copy and its own test database.
- **The human's attention sets the limit.** Every parallel agent produces a pull request to review, so run no more agents than the human can review well.

```mermaid
gitGraph
    commit id: "base"
    branch issue-12
    commit id: "12: change"
    checkout main
    branch issue-15
    commit id: "15: change"
    checkout main
    merge issue-12
    checkout issue-15
    merge main id: "15: update from base"
    checkout main
    merge issue-15
```

## Autonomous work

Autonomous means an agent picks up work, completes it and lands it with no human at either checkpoint. It is the goal for routine work and the riskiest mode, so it is **off by default** and expands only by these rules:

- **An approved list.** Autonomy covers only the kinds of work named on a list, never "everything except".
- **Earned per kind of work.** A kind of work joins the list only after a track record of delegated issues of that kind merging without being sent back.
- **Machines check everything.** Whatever the human would have checked is enforced by tests, hooks and CI before anything lands.
- **Reversible only.** No deleting data, no changing existing records, no releases.
- **Recorded.** Every action leaves a durable record.
- **One switch.** A single, documented switch turns autonomy off.

*Known as: levels of driving automation, defined in [SAE J3016](https://saemobilus.sae.org/content/j3016_202104), the standard the car industry uses to classify self-driving cars. Wikipedia has a [free summary of the levels](https://en.wikipedia.org/wiki/Self-driving_car#SAE_classification).*

- **Paired work is like level 2:** the system helps, and the driver supervises every moment.
- **Delegated work is like level 3:** the system drives, and hands control back when it meets something it can't handle.
- **Autonomous work is like level 4:** no driver, but only on roads approved in advance, its "operational design domain".
