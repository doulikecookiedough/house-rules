# Standards

The quality bar for what gets written in the repository, code and records alike.

## Code

When two of these pull against each other, the earlier one wins:

1. **Correct and safe.** It does what the issue says, keeps data intact, and keeps out whoever isn't allowed in.
2. **Conventional and simple.** It follows the framework's way and the patterns already in the codebase.
3. **Clear.** Someone reading it cold understands it. Names say what things are, and comments say why.
4. **Fast enough, as measured.** The stack's known traps, such as a database query for each row of a list, are bugs. Beyond those, only what a measurement shows is slow gets optimised.

- **Boring over clever.** Established tools over new ones, and plain code over metaprogramming or home-made mini-languages. A new library needs a reason the established option can't meet.
- **The simplest thing that meets the issue.** No options or general cases it doesn't need: a function before a class, and a class before a layer of them. Code the change makes unused is deleted in the same change.
- **Look before writing.** Use the pattern that already does the job, even where it would be designed differently today. If the pattern itself is the problem, fixing it is its own issue.
- **A rule lives in one place.** A fact about the domain, such as a limit or who may do what, is written once and used everywhere.
- **Similar code is shared the third time, not the first.** When the third time arrives inside an issue, the refactor comes first, in its own commit, and changes no behaviour.
- **One word for one idea.** If the business calls them clients, the code never calls them customers. Functions are verbs, things are nouns, and true-or-false values read as questions. A thing that is hard to name usually does too much.
- **Style follows the language's own guide,** enforced by its linter or formatter, never by hand.

## Testing

Checks are grouped into tiers by when they run, with the commands and time budgets in `custom/checks.md`:

| Tier | Runs | Holds |
|---|---|---|
| **Fast** | before every commit | unit tests and focused tests of the changed code, linters and formatters |
| **Full** | before a pull request, and in CI | every essential check, slow ones included, and security scans |
| **Extended** | on demand, on a schedule, or before a release | checks that are slow, costly or depend on outside services |

- **Every repository defines all three tiers from day one,** even when they run the same command. When a tier outgrows its budget, the agent proposes moving its slowest tests to the next tier, and never moves a test to hide that it's flaky.
- **A test checks behaviour, not implementation.** It uses the real code wherever it can, and fakes only what is slow or outside its control, such as the network, the clock and outside services.
- **It has been seen to fail.** A bug fix starts with a test that reproduces the bug.
- **It covers the worst case:** zero, one, the limit and one past it, the empty state, the failure path, and the user who isn't allowed.
- **It gives the same result every time,** alone, in any order, or in parallel.
- **It runs at the lowest level that can catch the problem,** with only the journeys that matter most tested end to end.

How much testing an issue needs follows its zone:

| Zone | Tests cover |
|---|---|
| **Every zone** | each checklist item that changes behaviour, and for a bug, the test that reproduced it |
| **Yellow and red** | each rule at its boundaries and each way it can refuse; for anything with states, each change it allows and each it must refuse |
| **Red** | also a step failing halfway, two requests arriving at once, and each role against each action; and the tests themselves, by breaking the code on purpose to see a test fail |

## Security

Work that touches security is red.

- **Trust nothing from outside.** Input is checked where it enters: its type, its size, and what it may contain. Queries, pages and shell commands are built by the framework, never by joining strings.
- **Every action checks permission on the server.** Access is denied by default and allowed for each role, with a test for who is refused. A check that errors, or a service that doesn't answer, refuses access.
- **Anything guessable has limited attempts:** logins, password resets and one-time codes.
- **Secrets come from the secret store,** never from the code, and never appear in logs, URLs, error messages or commits. A missing secret fails loudly when it is needed.
- **Personal data is collected only when needed, kept only as long as needed, and never logged.** Data that isn't held can't leak.
- **For web apps, the browser's protections are on:** HTTPS only, cookies that are secure and that scripts can't read, and a content security policy.
- **Errors tell the user little and the logs a lot,** without secrets or personal data.
- **A security check is never silenced.** Code a scanner flags is restructured until the scanner can see it is safe. The full checks include a security scanner and a dependency audit, and dependencies are updated one at a time, with their release notes read.

## Writing

Records are read far more often than they are written, and mostly scanned, so what matters goes where the eye lands first.

- **An issue, a plan or a pull request tells a story,** in as many paragraphs as it needs: what exists, why it needs to change, and what changes. The first sentence of each paragraph says what it is about.
- **A settled choice is part of the story,** stated as how the thing behaves, with its reason. Related work is linked in the sentence it relates to.
- **Facts a filter needs go on one line at the top,** such as an issue's zone.
- **One list, one kind of thing.** Reasoning goes in sentences, because a list of fragments drops the "so" and the "because". Each bullet holds one idea in about 30 words at most, and a list is numbered only when the order matters.
- **Headings mark parts a reader jumps between.** A record that fits on one screen leads its parts with bold labels instead.
- **Names from the code go in backticks:** files, commands, branches, labels and skill names.

## Diagrams

A diagram is required when explaining a race or anything else where the order of events across actors matters, a workflow with several steps or branches, a lifecycle of statuses, or a structure.

| Situation | Mermaid |
|---|---|
| Order in time across actors | `sequenceDiagram` |
| A workflow or a decision | `flowchart` |
| A lifecycle of statuses | `stateDiagram-v2` |
| Structure or containment | `flowchart` with `subgraph` |
| Branches and merges | `gitGraph` |
| A data model | `erDiagram` |

A comparison is a table, and reasoning is prose.

- **Records use Mermaid,** so a diagram changes in a diff like any other text. Conversation uses whatever the tool can draw.
- **One idea per diagram,** with at most about eight boxes, labelled with the names from the code and the issue.
- **Every diagram is framed:** a line before it says what it shows, and a line after it gives the takeaway.
