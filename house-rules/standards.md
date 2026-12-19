# Standards

The quality bar for what gets written in the repository, code and records alike.

## Code

Most work invents nothing new, so the conventional answer is usually the right one. This standard sets what code is written for, in order of priority, so builders and reviewers weigh the same things the same way.

### Priorities

When two of these pull against each other, the earlier one wins.

1. **Correct and safe.** It does what the issue says, keeps data intact, and keeps out whoever isn't allowed in, following [Security](#security).
2. **Conventional and simple.** It follows the framework's way and the patterns already in the codebase.
3. **Clear.** Someone reading it cold understands it. Names say what things are, and comments say why.
4. **Fast enough, as measured.** Performance work comes last, and only where a measurement calls for it.

*Known as: "make it work, make it right, make it fast", attributed to Kent Beck.*

### Boring over clever

- **The framework's way first.** A convention the whole community knows is easier to read, review and hand over than a better idea only this codebase uses.
- **Established tools over new ones.** A new library or technology needs a reason the established option can't meet, recorded where the decision is made. *Known as: [Choose Boring Technology](https://mcfunley.com/choose-boring-technology).*
- **Plain code over code that writes code.** No metaprogramming or home-made mini-languages where plain code does the job.

### Simplicity

- **The simplest thing that meets the issue.** No options, settings or general cases the issue doesn't need. *Known as: [YAGNI](https://martinfowler.com/bliki/Yagni.html), "you aren't gonna need it".*
- **The smallest structure that does the job:** a function before a class, and a class before a layer of them.
- **Code the change makes unused is deleted** in the same change, not left for later.

### Reuse or refactor

- **Look before writing.** Search the codebase for a pattern that already does the job, and use it. Two ways of doing one thing is a cost every reader pays.
- **Follow the existing pattern,** even where it would be designed differently today. Consistency beats a local improvement. If the pattern itself is the problem, propose fixing it as its own issue.
- **A rule lives in one place.** A fact about the domain, such as a limit or who may do what, is written once and used everywhere. *Known as: [don't repeat yourself](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself), which is about knowledge, not lines of code.*
- **Similar-looking code is shared the third time, not the first.** Two similar pieces are cheaper to live with than the wrong shared abstraction. *Known as: the [rule of three](https://en.wikipedia.org/wiki/Rule_of_three_(computer_programming)).*
- **When the third time arrives inside an issue,** the refactor comes first, in its own commit, and the change follows on top of it. A refactor that would reach beyond the issue, or grow large, becomes its own issue instead. *Known as: [preparatory refactoring](https://martinfowler.com/articles/preparatory-refactoring-example.html): make the change easy, then make the easy change.*
- **A refactor never changes behaviour.** The tests pass, unchanged, before and after it, so a refactor and a behaviour change never share a commit. *Known as: [refactoring](https://refactoring.com/), in Martin Fowler's sense of the word.*

### Names

- **A name says what a thing is or does,** in the domain's own words: `invoice_total`, not `calc` or `data2`.
- **One word for one idea, everywhere.** If the business calls them clients, the code never calls them customers. *Known as: a [ubiquitous language](https://martinfowler.com/bliki/UbiquitousLanguage.html).*
- **Functions are verbs, things are nouns, and true-or-false values read as questions:** `issue_credit_note`, `credit_note`, `paid?` or `is_paid`.
- **No abbreviations** beyond the ones the domain itself uses.
- **A name's length follows its reach.** A loop counter can be `i`; a name used across the codebase says everything it needs to.
- **A thing that is hard to name usually does too much,** and is a candidate for splitting.
- **Casing and layout follow the language's own style guide,** enforced by its linter or formatter in the fast checks, never by hand.

### Performance

- **The stack's known traps are avoided from the start,** such as running one database query for each row of a list. These are bugs, not optimisations.
- **Beyond that, only what a measurement shows is slow gets optimised,** and a test or benchmark keeps the gain from slipping back.

*Known as: the warning against [premature optimisation](https://en.wikipedia.org/wiki/Program_optimization#When_to_optimize), from Donald Knuth.*

## Testing

Tests prove that work does what its issue says, and keeps doing it. This standard sets how tests are organised, what makes a test good, and how much testing is enough.

### Tiers

Checks are grouped by when they run, so it is always clear what must pass now.

| Tier | Runs | Holds |
|---|---|---|
| **Fast** | before every commit | unit tests and focused tests of the changed code; linters and formatters |
| **Full** | before a pull request, and in CI | every essential check, including slow ones: database, browser and integration tests, and security scans |
| **Extended** | on demand, on a schedule, or before a release | optional checks that are slow, costly or depend on outside services, such as end-to-end tests against real providers, and performance tests |

- **Every repository defines all three tiers from day one,** even when they run the same command. When a tier grows, splitting it changes a command, not the tests.
- **Slow tests are tagged from the start,** with the test framework's tags or markers, so a split costs nothing when it comes.
- **Each tier has a time budget,** set in `custom/checks.md`. When a tier outgrows its budget, the agent proposes moving its slowest tests to the next tier.
- **A new test goes in the fastest tier it can run in.** Moving a test to a slower tier needs a reason, and never hides a flaky test. A flaky test is fixed or reported, because hiding it weakens a check.

*Known as: the [test pyramid](https://martinfowler.com/bliki/TestPyramid.html), many fast tests and few slow ones, run in the stages of a [deployment pipeline](https://martinfowler.com/bliki/DeploymentPipeline.html).*

### What makes a test good

- **It checks behaviour, not implementation.** It asserts what the code does for whoever calls it, so a refactor that keeps the behaviour keeps the test passing. It uses the real code wherever it can, and fakes only what is slow or outside the test's control, such as the network, the clock and outside services. *Known as: classical testing, as opposed to mockist, from [Mocks Aren't Stubs](https://martinfowler.com/articles/mocksArentStubs.html).*
- **It has been seen to fail.** A test that has never failed may not test anything. A bug fix starts with a test that reproduces the bug.
- **It covers the worst case, not only the typical one:** zero, one, the limit and one past it; the empty state; the largest input; the failure path; and the user who isn't allowed. A check that only covers the typical case passes exactly when it is least needed. *Known as: [boundary-value analysis](https://en.wikipedia.org/wiki/Boundary-value_analysis).*
- **It gives the same result every time,** in any order, alone or in parallel. The clock, randomness and shared data are under the test's control, and each test builds the data it needs.
- **It runs at the lowest level that can catch the problem.** Rules and calculations are tested on their own, the pieces working together in a few integration tests, and only the journeys that matter most end to end.
- **It reads as a specification.** Its name states the behaviour, and its body sets up, acts once, and checks the result.

### How much is enough

Testing effort follows the issue's [risk zone](rules.md#risk):

| Zone | Tests cover |
|---|---|
| **Every zone** | each item on the issue's checklist that changes behaviour, and for a bug, the test that reproduced it |
| **Yellow and red** | each rule at its boundaries and each way it can refuse; for anything with states, each change it allows and each it must refuse |
| **Red** | also: a step failing halfway, two requests arriving at once, and each role against each action it must be allowed or refused |

- **For red work, check the tests themselves** by breaking the code on purpose. If changing a `>` to `>=` doesn't fail a test, the tests are too weak. *Known as: [mutation testing](https://en.wikipedia.org/wiki/Mutation_testing).*
- **Coverage shows which code ran, not what was checked.** A low number is a warning; a high number is never proof.

*Known as: [risk-based testing](https://en.wikipedia.org/wiki/Risk-based_testing), which spends testing effort where a failure would cost the most.*

## Security

Security mistakes are the costly kind: they leak data, let the wrong person in, or can't be taken back. Work that touches security is red, following [Risk](rules.md#risk). This standard sets what safe code does, whatever the stack.

### Input and output

- **Trust nothing from outside.** Anything a user, a browser or another system sends is checked where it enters: its type, its size, and what it may contain. Every attack starts as input.
- **The framework builds queries and pages.** Its parameterised queries and escaping stay on, and SQL, HTML and shell commands are never built by joining strings. String-built queries are how injection happens.
- **Errors tell the user little and the logs a lot.** A user sees a plain message; the detail goes to the logs, without secrets or personal data.

### Access

- **Every action checks permission on the server.** A hidden button isn't a permission, and the server is the only place a check can't be skipped.
- **Access is denied by default** and allowed for each role explicitly. Every new action has a test for who is refused. *Known as: the [principle of least privilege](https://en.wikipedia.org/wiki/Principle_of_least_privilege).*
- **Anything guessable has limited attempts:** logins, password resets and one-time codes.
- **When something unexpected happens, the answer is no.** A check that errors, or a service that doesn't answer, refuses access rather than granting it. *Known as: [failing safe](https://en.wikipedia.org/wiki/Fail-safe).*

### Secrets and personal data

- **Secrets come from the secret store,** never from the code. They never appear in logs, URLs, error messages or commits.
- **A missing secret fails loudly when it is needed,** never silently.
- **Personal data is collected only when needed, kept only as long as needed, and never logged.** Data that isn't held can't leak.
- **For web apps, the browser's protections are on:** HTTPS only, secure cookies that scripts can't read, and a content security policy.

### Checks

- **A security check is never silenced.** When a scanner flags code, the code is restructured until the scanner can see it is safe. An ignore list hides the next real problem behind the last false alarm.
- **The full checks include a security scanner and a dependency audit,** wherever the stack has them.
- **Dependencies are updated deliberately,** one at a time, with their release notes read. Most of the code an app ships, nobody on the team wrote.

*Known as: the [OWASP Top 10](https://owasp.org/www-project-top-ten/), the most common risks to web applications, and [defence in depth](https://en.wikipedia.org/wiki/Defense_in_depth_(computing)): several layers, so one failure isn't a breach.*

## Writing

These standards apply to the records written as work goes on: issues, plans, reviews, pull requests and handbacks, whether a person or an agent writes them.

A record is read far more often than it is written, and mostly scanned. A reader decides within seconds whether to read on, so what matters goes where the eye lands first.

### Layout

- **An issue, a plan or a pull request tells a story.** Its paragraphs take a reader from what exists, to why it needs to change, to what changes, each following from the one before. It has as many paragraphs as the story needs.
- **The first sentence of a paragraph says what it is about,** so a reader can skim the openings and still follow.
- **One list, one kind.** A list holds one kind of thing, such as the pieces of work in an issue or the changes in a pull request's summary. A story told as a list, or a list that mixes descriptions with tasks, leaves the reader to work out how the items connect.
- **A settled choice is part of the story,** stated as how the thing behaves, with its reason.
- **Related work is linked in the sentence it relates to,** including any issue that covers something left out.
- **Facts an agent or a filter needs go on one line at the top,** such as an issue's zone.
- **Headings mark parts a reader jumps between,** such as a pull request's Summary and What this does. A short record needs none, and one that fits on one screen leads its parts with bold labels, as a handback does.

*Known as: front-loading. Readers scan the top of a page and the start of each line, in what the Nielsen Norman Group calls the [F-shaped pattern](https://www.nngroup.com/articles/f-shaped-pattern-reading-web-content/), so the first sentence of each paragraph carries its point.*

### Lists

- **Reasoning goes in sentences.** A list suits parallel items that stand alone. An explanation needs its "so" and "because", which a list of fragments drops.
- **One idea per bullet.** A bullet that holds two ideas becomes two bullets.
- **Steps done in order are numbered.** A numbered list says the order matters, and a bulleted list says it doesn't.
- **About 30 words at most.** A longer bullet is split, or its detail moves into sub-bullets.
- **No chains.** A semicolon inside a bullet usually joins two bullets.
- **A bold label leads each item** only where a reader scans the list for one item, such as a plan's questions or a review's findings.

### Punctuation and names

- **Explanations end with a full stop:** paragraphs, "None." under a heading, a pull request's closing `Closes` line, and bullets that give a reason or a judgement, such as a review finding or a plan's question.
- **Entries take none:** fact lines, checkboxes, a pull request's Summary, numbered steps, and the items of a log, such as a handback's Done and Decided lists or a review's Checked and Outside lists. They work like the rows of a table.
- **A bullet of more than one sentence is an explanation.**
- **Names from the code go in backticks:** files, commands, branches, labels and skill names.

### Example

Before, as one dense block:

```markdown
**In scope:** the credit note record; its validations; a switch that keeps credit notes off.
**Out of scope:** showing credit notes (#22); issuing them (#23).
**Done when:** a credit note can be saved against an invoice; one that would take the balance below zero is rejected.
**Zone:** yellow. A new data model, not yet used.
```

After, the same issue is the [issue template's example](templates/issue.md#example): a story in a few paragraphs, then one checklist of the work.

## Diagrams

These standards apply to everyone who writes for the repository, human or agent.

### When a diagram is required

A diagram is required whenever one of these is explained, whether in an issue, a pull request, a review, or a conversation:

- **a race condition,** or anything else where the order of events across more than one actor matters;
- **a workflow** with several steps or any branching;
- **a lifecycle:** statuses and the transitions between them;
- **a structure:** what contains what, or what talks to what.

### Which kind

| Situation | Diagram | Mermaid |
|---|---|---|
| Order in time across actors: race conditions, requests, handshakes | Sequence diagram | `sequenceDiagram` |
| A workflow, process or decision | Flowchart | `flowchart` |
| A lifecycle of statuses | State diagram | `stateDiagram-v2` |
| Structure, layers or containment | Flowchart with subgraphs | `flowchart` with `subgraph` |
| Branches and merges | Git graph | `gitGraph` |
| A data model | Entity-relationship diagram | `erDiagram` |
| A comparison | A table, not a diagram | — |
| Reasoning and trade-offs | Prose, not a diagram | — |

### How to draw one

- **Records use Mermaid.** In issues, pull requests, reviews and docs, a diagram is a fenced `mermaid` code block. [GitHub draws it](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams), and it changes in a diff like any other text. Never use a picture of a diagram: it can't be reviewed line by line, and it drifts out of date unnoticed.
- **Conversation uses whatever the tool can draw,** following the same choices.
- **One idea per diagram.** A diagram that needs more than about eight boxes becomes an overview plus separate details.
- **Use the names from the code and the issue,** so the diagram and the code can be matched.
- **Keep labels short.** Detail goes in the prose around the diagram.
- **Highlight the one thing that matters,** such as the window in which a race happens.
- **Frame every diagram with prose.** It follows the paragraph it explains, or sits in a record's own Diagram section. Either way, a line before it says what it shows, and a line after it gives the takeaway. A diagram supports an explanation and never replaces one.

### Example: a race condition

Two people are told the same seat is free before either books it:

```mermaid
sequenceDiagram
    participant Ana
    participant Booking as Booking system
    participant Ben
    Ana->>Booking: Is seat 12 free?
    Booking-->>Ana: Yes
    rect rgba(239, 159, 39, 0.2)
        Note over Ana,Ben: Race window, both told the seat is free and neither has booked
        Ben->>Booking: Is seat 12 free?
        Booking-->>Ben: Yes
    end
    Ana->>Booking: Book seat 12
    Booking-->>Ana: Booked
    Ben->>Booking: Book seat 12
    Booking-->>Ben: Booked, so seat 12 is now double-booked
```

Each request is correct on its own. The bug is the overlap: Ben's check lands between Ana's check and her booking. Prose tells one timeline at a time, which hides an overlap like this. A sequence diagram puts the timelines side by side, so the overlap shows.

*Known as: a [sequence diagram](https://en.wikipedia.org/wiki/Sequence_diagram), from UML. The diagrams above are written in [Mermaid](https://mermaid.js.org/intro/).*
