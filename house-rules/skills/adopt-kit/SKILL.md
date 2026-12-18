---
name: adopt-kit
description: Set house-rules up in a repository it has been copied into (survey the repository without changing it, draft its own custom/ files one at a time for the human to approve, point its instruction files at the kit, and create the zone labels), ending on a branch ready for review. Use when the adoption check at the start of a session finds the kit isn't adopted, or when the human asks to adopt the kit.
---

# Adopt the kit

**Starts from:** the adoption check at the start of a session, when `custom/about.md` is missing or names another repository, or the human asking to adopt the kit.
**Hands to:** [`review-code`](../review-code/SKILL.md), and once the adoption is merged, [`triage-issues`](../triage-issues/SKILL.md) for the open issues without a zone.

This skill is always paired. Everything it writes describes the repository, and only the human can confirm the description is right. Besides committing the kit itself, it changes nothing outside `custom/`, the pointer block in the instruction files and the zone labels.

## 1. Read the kit

Read the whole kit, starting at the [router](../../README.md). The drafts follow [Risk](../../rules/risk.md), [Commits](../../rules/commits.md) and [Testing](../../standards/testing.md), and step 4 compares every rule in the kit with the repository's own.

## 2. Survey the repository

The survey only reads: it installs nothing, commits nothing and creates nothing.

- **Its remote and tracker:** the repository's `owner/name`, as the `origin` remote's URL gives it, the default branch, and the labels the tracker already has.
- **Its history:** every commit message, with how often each prefix is used and when it was last used, so an older spelling still in use isn't missed.
- **Its code:** the folders and what lives in each, and the parts that hold records, money or access, or that are hard to undo.
- **Its checks:** the CI workflows, the scripts, and the test, lint and scan commands the README gives, with how long each takes. Where the checks can't be run here, recent CI runs give their times.
- **Its working rules:** the instruction files at the root, such as `AGENTS.md` and `CLAUDE.md`, and any other file that sets rules for the work, such as the README, a contributing guide or a pull request template. Ask which agent tools the team uses, since each reads its own instruction file.

## 3. Draft `custom/`, one file at a time

Fetch, then branch from the freshly fetched default branch. Draft each file, show it, wait for the human's yes, and commit it before drafting the next. A file left from another repository is replaced by its draft.

The first commit adds the kit itself together with `commit-areas.md`, so the kit's own area is registered in the commit that first uses it. It holds more files than [Commits](../../rules/commits.md#size) allows, and the human hears why before it's made: the kit is copied in whole and reviewed as one unit.

1. **`commit-areas.md`:** the areas, from the prefixes already in the history and the folders of the code, each with what it covers. One area covers the kit itself and the pointer block, such as `house-rules`, and the adoption's own commits use it.
2. **`about.md`:** the repository's `owner/name`, the base branch pull requests target, and the tracker, with whether it has labels.
3. **`risk-zones.md`:** one row per area of the code, with its paths, its zone and why, following [Deciding a zone](../../rules/risk.md#deciding-a-zone). Anything that holds records, money or access, or is hard to undo, is red.
4. **`checks.md`:** the commands for the Fast, Full and Extended tiers, sorted by when they can run and how long they take, following [Tiers](../../standards/testing.md#tiers), with a time budget for each. A tier with nothing in it yet says so.

## 4. Point the instruction files at the kit

- **Add the pointer block where it's missing,** at the top of each instruction file at the root, or create `AGENTS.md` if there is none. A file that already has the block is left alone, so adopting twice adds nothing.

  ```markdown
  <!-- house-rules:start -->
  This repository follows house-rules. At the start of every session, read `house-rules/README.md` and follow it. Where this file and house-rules disagree, ask before acting.
  <!-- house-rules:end -->
  ```

- **Change nothing else at the root.** List each place where an instruction file disagrees with the kit, quoting both, and the human settles each one.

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

The adoption is a change like any other: hand the branch to [`review-code`](../review-code/SKILL.md), then to [`open-pr`](../open-pr/SKILL.md). Once it is merged, offer [`triage-issues`](../triage-issues/SKILL.md) for the open issues without a zone.

## Updating the kit

A newer kit replaces every file in `house-rules/` except `custom/`, which belongs to this repository. Edits made to the kit's own files here are lost in an update, so a rule specific to this repository goes in `custom/`. Review the update's diff before committing it, like any other change.

## On GitHub

| Step | Command |
|---|---|
| The remote's name | `git remote get-url origin` |
| The default branch | `gh repo view --json defaultBranchRef -q .defaultBranchRef.name` |
| Every commit message, with its date | `git log --no-merges --format='%cs %s'` |
| The CI workflows | `ls .github/workflows` |
| Recent CI runs, then one run's step times | `gh run list --limit 5`, then `gh run view <run-id>` |
| Branch from the default branch | `git switch --no-track -c chore-adopt-house-rules origin/<default branch>` |
| Create a zone label | `gh label create "zone: yellow" --color FBCA04 --description "Delegated; the commit plan is approved before building"` |
| Check the labels | `gh label list --limit 100` |
