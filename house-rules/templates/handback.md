# Handback

A handback records where a session left off, so the next session can start from it. It is a record, so it is precise and impersonal, carries no meta-commentary, and fits on one screen.

## Where it goes

- **Work with an issue:** a comment on that issue.
- **Work without an issue:** the top of `~/.house-rules/handbacks/<repo>.md`, newest first, keeping the last five.

## Template

```markdown
## Handback · YYYY-MM-DD

**Next step:** the single proposed next action
**Open questions:** what is waiting on the human

**Where things stand:** the branch, whether it is clean, and open pull requests with their CI status
**Done:**
- what this session finished, with its commit hash

**Decided:**
- each decision made, with where it is recorded

**Watch for:** anything else the next session must know
```

- **The text follows [Writing](../standards.md#writing).** The next step and the open questions come first, because they are what the next session acts on.
- **Every line is a fact,** so a handback fits on one screen, and its parts lead with bold labels rather than section headings.
- **Nothing to report reads "none".**

## Example

```markdown
## Handback · 2026-12-16

**Next step:** add the credit-note case once the open question is answered
**Open questions:** whether credit notes count toward the total

**Where things stand:** branch `feature-12-invoice-totals` is clean, and pull request #14 is open with CI passing
**Done:**
- validated invoice totals (a1b2c3d)
- added the logo preview to the settings page (d4e5f6a)

**Decided:**
- totals round half up, recorded in #12

**Watch for:** the staging deploy needs the new environment variable
```
