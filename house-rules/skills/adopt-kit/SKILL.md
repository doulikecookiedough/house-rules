---
name: adopt-kit
description: Set house-rules up in a repository it has been copied into (survey the repository without changing it, draft its own custom/ files one at a time for the human to approve, point its instruction files at the kit, and create the zone labels), ending on a branch ready for review. Use when the adoption check at the start of a session finds the kit isn't adopted, or when the human asks to adopt the kit.
---

# Adopt the kit

**Starts from:** the adoption check at the start of a session, when `custom/about.md` is missing or names another repository, or the human asking to adopt the kit.
**Hands to:** [`review-code`](../review-code/SKILL.md), and once the adoption is merged, [`triage-issues`](../triage-issues/SKILL.md) for the open issues without a zone.

This skill is always paired. Everything it writes describes the repository, and only the human can confirm the description is right. Besides committing the kit itself and carrying out what the human settles in step 4, it changes nothing outside `custom/`, the pointer block in the instruction files and the zone labels.

## 1. Read the kit

Read the whole kit, starting at the [router](../../README.md). The drafts follow [Risk](../../rules/risk.md), [Commits](../../rules/commits.md) and [Testing](../../standards/testing.md), and step 4 compares every rule in the kit with the repository's own.

## 2. Survey the repository

The survey only reads: it installs nothing, runs none of the repository's checks, commits nothing and creates nothing.

- **Its remote and tracker:** the repository's `owner/name`, as the `origin` remote's URL gives it, or the `upstream` remote's in a fork, the base branch that pull requests target, and the labels the tracker already has. The base branch is usually the default branch, and recent pull requests show whether it is.
- **Its history:** every commit message, with how often each prefix is used and when it was last used, so an older spelling still in use isn't missed. Note the format too, such as a type like `feat` with a scope in brackets, or a trailer a check requires.
- **Its code:** the folders and what lives in each, and the parts that hold records, money or access, or that are hard to undo.
- **Its checks:** the CI workflows, the scripts, and the test, lint and scan commands the README gives, with how long each takes, from recent CI runs. A check run here to time it is shown to the human first and run only on a yes, and the Extended tier is never run.
- **Its working rules:** the instruction files at the root, such as `AGENTS.md` and `CLAUDE.md`, and any other file that sets rules for the work, such as the README, a contributing guide or a pull request template. Ask which agent tools the team uses, since each reads its own instruction file.

## 3. Draft `custom/`, one file at a time

Fetch, then branch from the freshly fetched base branch, with nothing uncommitted apart from the copied kit. Any `custom/` files left from another repository are removed first, so none of them is ever read as this one's. Draft each file, show it, wait for the human's yes, and commit it before drafting the next.

The first commit adds the kit itself together with `commit-areas.md`, so the kit's own area is registered in the commit that first uses it. Any disagreement about the commit format is settled before it, since every adoption commit uses that format. It holds more files than [Commits](../../rules/commits.md#size) allows, and the human hears why before it's made: the kit is copied in whole and reviewed as one unit. If the kit is already committed, the first commit holds only `commit-areas.md`. Each commit runs the repository's Fast checks, and if one rejects the kit's own files, the human decides how to handle it.

Each file is short, and its shape is the one below.

1. **`commit-areas.md`:** a table of Area and Use for, from the prefixes already in the history and the folders of the code. A type such as `feat` or `fix` isn't an area, though a scope in brackets is close to one. One area covers the kit itself and the pointer block, such as `house-rules`, and the adoption's own commits use it. A spelling the history uses but the list retires is named under the table, with the area that replaces it.
2. **`risk-zones.md`:** the table [The repository's list](../../rules/risk.md#the-repositorys-list) describes, with each zone decided as in [Deciding a zone](../../rules/risk.md#deciding-a-zone). The human confirms where the line between red and yellow falls.
3. **`checks.md`:** a table of Tier, Budget and Checks, with the commands for the Fast, Full and Extended tiers, following [Tiers](../../standards/testing.md#tiers). All three tiers are defined, even when two run the same command or one has no checks yet. Each budget comes from the tier's recent times, with room to grow.
4. **`about.md`:** a line each for the repository's `owner/name`, the base branch pull requests target, and the tracker, with whether it has labels. Any other branch an agent must know about, such as one that deploys to production, gets a line too. It comes last, because the adoption check trusts it: once it names this repository, every new session reads the other files as this one's.

   ```markdown
   - **Repository:** `owner/name`, as its `origin` remote names it
   - **Base branch:** `main`, the branch pull requests target
   - **Tracker:** GitHub issues, with labels
   ```

If the session ends before `about.md` is committed, leave a handback in `~/.house-rules/handbacks/<repo>.md`, so the next session knows the adoption is half done.

*Known as: a commit marker. A batch job writes its success marker only after every output is in place, so a reader that sees the marker can trust the rest.*

## 4. Point the instruction files at the kit

- **Add the pointer block where it's missing,** above everything else in the instruction file of each agent tool the team uses, creating that file if it doesn't exist yet. A file that already has the block is left alone, so adopting twice adds nothing. A file one person keeps outside version control gets no block, and an instruction file for a tool no one uses any more is listed for the human.

  ```markdown
  <!-- house-rules:start -->
  This repository follows house-rules. At the start of every session, read `house-rules/README.md` and follow it. Where this file and house-rules disagree, ask before acting.
  <!-- house-rules:end -->
  ```

- **List each disagreement, and change nothing else at the root without a yes.** Quote both sides of each place where the repository's working rules disagree with the kit. The human settles each one, and the agent carries out the answer:
  - a rule specific to this repository goes in a new file in `custom/`, which the router reads with the profiles
  - a personal preference goes in the human's own `~/.house-rules/profile.md`
  - a line the kit replaces comes out of the instruction file
  - anything else becomes an issue, on this repository, or on house-rules' own for a change to the kit

*Known as: a [single source of truth](https://en.wikipedia.org/wiki/Single_source_of_truth). Each tool reads its own instruction file, and every file points to the same kit, so no copy can drift from the others.*

## 5. Create the zone labels

On the human's yes, create any of the three labels that don't exist yet:

| Label | Colour | Description |
|---|---|---|
| `zone: green` | `0E8A16` | Delegated |
| `zone: yellow` | `FBCA04` | Delegated; the commit plan is approved before building |
| `zone: red` | `B60205` | Paired |

Then list every label to check all three exist. A filtered search can miss a label created moments before.

On a tracker without labels, the Zone line in each issue's body is the zone's only record, and `triage-issues` finds the issues without a zone by reading their bodies. No custom fields are used.

## 6. Hand over

The adoption is a change like any other: hand the branch to [`review-code`](../review-code/SKILL.md), then to [`open-pr`](../open-pr/SKILL.md). It has no issue, so this skill is its brief. The review checks the branch against its steps, which stand in for an issue's checklist in the Definition of Done. Findings are answered here, paired, the way [`implement-issue`](../implement-issue/SKILL.md#answering-a-review) answers them, and the pull request is titled `Chore: Adopt house-rules`, with no `Closes` line. Once it is merged, offer [`triage-issues`](../triage-issues/SKILL.md) for the open issues without a zone.

## Updating the kit

A newer kit replaces every file in `house-rules/` except `custom/`, which belongs to this repository. Edits made to the kit's own files here are lost in an update, so a rule specific to this repository goes in `custom/`. Review the update's diff before committing it, like any other change.

## On GitHub

| Step | Command |
|---|---|
| The repository's `owner/name` | `git remote get-url origin` |
| The default branch | `gh repo view --json defaultBranchRef -q .defaultBranchRef.name` |
| The branches recent pull requests target | `gh pr list --state all --limit 10 --json baseRefName` |
| Every commit message, with its date | `git log --no-merges --format='%cs %s'` |
| The CI workflows | `ls .github/workflows` |
| Recent CI runs, then one run's step times | `gh run list --limit 5`, then `gh run view <run-id>` |
| Fetch, then branch from the base | `git fetch origin`, then `git switch --no-track -c chore-adopt-house-rules origin/<base>` |
| Create a zone label | `gh label create "zone: yellow" --color FBCA04 --description "Delegated; the commit plan is approved before building"` |
| Check the labels | `gh label list --limit 100` |
