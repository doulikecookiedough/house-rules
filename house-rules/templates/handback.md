# Handback

A handback records where a session left off, so the next session can start from it. It is a record, so it is precise and impersonal, carries no meta-commentary, and fits on one screen.

## Where it goes

- **Work with an issue:** a comment on that issue.
- **Work without an issue:** the top of `~/.house-rules/handbacks/<repo>.md`, newest first, keeping the last five.

## Template

```markdown
## Handback · YYYY-MM-DD

**Where things stand:** the branch, whether it is clean, and open pull requests with their CI status.
**Done:** what this session finished, with commit hashes.
**Decided:** each decision made, with where it is recorded.
**Open questions:** what is waiting on the human.
**Next step:** the single proposed next action.
**Watch for:** anything else the next session must know.
```

A line with nothing to report reads "None".

## Example

```markdown
## Handback · 2026-12-16

**Where things stand:** branch `feature-12-invoice-totals`, clean; pull request #14 open, CI passing.
**Done:** validated invoice totals (a1b2c3d); added the logo preview to the settings page (d4e5f6a).
**Decided:** totals round half up, recorded in #12.
**Open questions:** whether credit notes count toward the total.
**Next step:** add the credit-note case once that question is answered.
**Watch for:** the staging deploy needs the new environment variable.
```
