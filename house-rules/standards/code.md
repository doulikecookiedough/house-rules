# Code

Most work invents nothing new, so the conventional answer is usually the right one. This standard sets what code is written for, in order of priority, so builders and reviewers weigh the same things the same way.

## Priorities

When two of these pull against each other, the earlier one wins.

1. **Correct and safe.** It does what the issue says, keeps data intact, and keeps out whoever isn't allowed in, following [Security](security.md).
2. **Conventional and simple.** It follows the framework's way and the patterns already in the codebase.
3. **Clear.** Someone reading it cold understands it. Names say what things are, and comments say why.
4. **Fast enough, as measured.** Performance work comes last, and only where a measurement calls for it.

*Known as: "make it work, make it right, make it fast", attributed to Kent Beck.*

## Conventional over clever

- **The framework's way first.** A convention the whole community knows is easier to read, review and hand over than a better idea only this codebase uses.
- **Established tools over new ones.** A new library or technology needs a reason the established option can't meet, recorded where the decision is made. *Known as: [Choose Boring Technology](https://mcfunley.com/choose-boring-technology).*
- **Plain code over code that writes code.** No metaprogramming or home-made mini-languages where plain code does the job.
- **A rule lives in one place.** A fact about the domain, such as a limit or who may do what, is written once and used everywhere. *Known as: [don't repeat yourself](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself), which is about knowledge, not lines of code.*
- **Similar-looking code is shared the third time, not the first.** Two similar pieces are cheaper to live with than the wrong shared abstraction. *Known as: the [rule of three](https://en.wikipedia.org/wiki/Rule_of_three_(computer_programming)).*

## Performance

- **The stack's known traps are avoided from the start,** such as running one database query for each row of a list. These are bugs, not optimisations.
- **Beyond that, only what a measurement shows is slow gets optimised,** and a test or benchmark keeps the gain from slipping back.

*Known as: the warning against [premature optimisation](https://en.wikipedia.org/wiki/Program_optimization#When_to_optimize), from Donald Knuth.*
