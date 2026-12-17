# Code

Most work invents nothing new, so the conventional answer is usually the right one. This standard sets what code is written for, in order of priority, so builders and reviewers weigh the same things the same way.

## Priorities

When two of these pull against each other, the earlier one wins.

1. **Correct and safe.** It does what the issue says, keeps data intact, and keeps out whoever isn't allowed in, following [Security](security.md).
2. **Conventional and simple.** It follows the framework's way and the patterns already in the codebase.
3. **Clear.** Someone reading it cold understands it. Names say what things are, and comments say why.
4. **Fast enough, as measured.** Performance work comes last, and only where a measurement calls for it.

*Known as: "make it work, make it right, make it fast", attributed to Kent Beck.*

## Boring over clever

- **The framework's way first.** A convention the whole community knows is easier to read, review and hand over than a better idea only this codebase uses.
- **Established tools over new ones.** A new library or technology needs a reason the established option can't meet, recorded where the decision is made. *Known as: [Choose Boring Technology](https://mcfunley.com/choose-boring-technology).*
- **Plain code over code that writes code.** No metaprogramming or home-made mini-languages where plain code does the job.

## Simplicity

- **The simplest thing that meets the issue.** No options, settings or general cases the issue doesn't need. *Known as: [YAGNI](https://martinfowler.com/bliki/Yagni.html), "you aren't gonna need it".*
- **The smallest structure that does the job:** a function before a class, and a class before a layer of them.
- **Code the change makes unused is deleted** in the same change, not left for later.

## Reuse or refactor

- **Look before writing.** Search the codebase for a pattern that already does the job, and use it. Two ways of doing one thing is a cost every reader pays.
- **Follow the existing pattern,** even where it would be designed differently today. Consistency beats a local improvement. If the pattern itself is the problem, propose fixing it as its own issue.
- **A rule lives in one place.** A fact about the domain, such as a limit or who may do what, is written once and used everywhere. *Known as: [don't repeat yourself](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself), which is about knowledge, not lines of code.*
- **Similar-looking code is shared the third time, not the first.** Two similar pieces are cheaper to live with than the wrong shared abstraction. *Known as: the [rule of three](https://en.wikipedia.org/wiki/Rule_of_three_(computer_programming)).*
- **When the third time arrives inside an issue,** the refactor comes first, in its own commit, and the change follows on top of it. A refactor that would reach beyond the issue, or grow large, becomes its own issue instead. *Known as: [preparatory refactoring](https://martinfowler.com/articles/preparatory-refactoring-example.html): make the change easy, then make the easy change.*
- **A refactor never changes behaviour.** The tests pass, unchanged, before and after it, so a refactor and a behaviour change never share a commit. *Known as: [refactoring](https://refactoring.com/), in Martin Fowler's sense of the word.*

## Names

- **A name says what a thing is or does,** in the domain's own words: `invoice_total`, not `calc` or `data2`.
- **One word for one idea, everywhere.** If the business calls them clients, the code never calls them customers. *Known as: a [ubiquitous language](https://martinfowler.com/bliki/UbiquitousLanguage.html).*
- **Functions are verbs, things are nouns, and true-or-false values read as questions:** `issue_credit_note`, `credit_note`, `paid?` or `is_paid`.
- **No abbreviations** beyond the ones the domain itself uses.
- **A name's length follows its reach.** A loop counter can be `i`; a name used across the codebase says everything it needs to.
- **A thing that is hard to name usually does too much,** and is a candidate for splitting.
- **Casing and layout follow the language's own style guide,** enforced by its linter or formatter in the fast checks, never by hand.

## Performance

- **The stack's known traps are avoided from the start,** such as running one database query for each row of a list. These are bugs, not optimisations.
- **Beyond that, only what a measurement shows is slow gets optimised,** and a test or benchmark keeps the gain from slipping back.

*Known as: the warning against [premature optimisation](https://en.wikipedia.org/wiki/Program_optimization#When_to_optimize), from Donald Knuth.*
