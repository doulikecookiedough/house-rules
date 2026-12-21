# Standards

The quality bar for what gets written in the repository, code and records alike.

## Code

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

## Testing

Checks run in three tiers, with the commands and time budgets in `custom/checks.md`:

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

## Security

Work that touches security is red.

- **Access is denied by default** and checked on the server for every action, with a test for who is refused. A check that errors, or a service that doesn't answer, refuses access.
- **Anything guessable has limited attempts:** logins, password resets and one-time codes.
- **Secrets never appear in the code, logs, URLs, error messages or commits,** and a missing secret fails loudly when it is needed.
- **Personal data is collected only when needed, kept only as long as needed, and never logged.**
- **For web apps, the browser's protections are on:** HTTPS only, cookies that are secure and that scripts can't read, and a content security policy.
- **A security check is never silenced.** Code a scanner flags is restructured until the scanner can see it is safe.
- **An agent that updates a dependency,** such as to fix a failing scan, reads its release notes first.

## Writing

Records are read far more often than they are written, and mostly scanned, so what matters goes where the eye lands first.

- **An issue, a plan or a pull request tells a story,** in as many paragraphs as it needs: what exists, why it needs to change, and what changes. The first sentence of each paragraph says what it is about.
- **A settled choice is part of the story,** stated as how the thing behaves, with its reason. Related work is linked in the sentence it relates to.
- **An outside source is named with the part relied on,** linked where possible, with the version or date read if it changes. Quoting it means copying its own words, checked word for word.
- **One list, one kind of thing.** Reasoning goes in sentences, because a list of fragments drops the "so" and the "because". Each bullet holds one idea in about 30 words at most.
- **Headings mark parts a reader jumps between.** A record that fits on one screen leads its parts with bold labels instead.

## Diagrams

- **A diagram is required** when explaining a race, a workflow with steps or branches, a lifecycle of statuses, or a structure. A comparison is a table, and reasoning is prose.
- **Records use Mermaid,** so a diagram changes in a diff like any other text.
- **One idea per diagram,** with at most about eight boxes, labelled with the names from the code and the issue.
- **Every diagram is framed:** a line before it says what it shows, and a line after it gives the takeaway.
