---
name: adopt-kit
description: Set house-rules up in a repository it has been installed into (survey the repository without changing it, draft its own custom/ files one at a time for the human to approve, point its instruction files at the kit, and create the zone labels), ending on a branch ready for review. Use when the adoption check finds the kit isn't adopted, when the human asks to adopt the kit, or when an installed kit is updated.
---

# Adopt the kit

**Starts from:** the adoption check, when `custom/about.md` is missing or names another repository; the human asking to adopt the kit; or the report of `hrules update`, for [Updating the kit](#updating-the-kit).
**Hands to:** [`review-code`](../review-code/SKILL.md), and once the adoption is merged, [`plan-work`](../plan-work/SKILL.md) to triage the open issues without a zone.

This skill is always paired, because only the human can confirm the repository is described right. Besides committing the kit itself, it changes only `custom/`, the pointer block in the instruction files, and the zone labels.

## 1. Survey, changing nothing

Read the kit, starting at the [README](../../README.md). Then survey the repository. The survey installs, commits and creates nothing. It runs one of the repository's checks only on a yes, to time it, and never runs the Extended tier.

- **Its remote:** the repository's `owner/name`, from the `origin` remote, or `upstream` in a fork; the base branch pull requests target; and the labels its tracker already has.
- **Its history:** each commit prefix, with how often it is used and when it was last used, and the format, such as a type like `feat` with a scope in brackets, or a trailer a check requires.
- **Its code:** the folders and what lives in each, and the parts that hold records, money or access, or are hard to undo.
- **Its checks:** the CI workflows, scripts, and the test, lint and scan commands, with how long each takes in recent CI runs.
- **Its working rules:** the instruction files, such as `AGENTS.md` and `CLAUDE.md`, and any other file that sets rules for the work, such as a contributing guide or a pull request template. Ask which agent tools the team uses, since each reads its own instruction file.

## 2. Draft `custom/`, one file at a time

If the branch `chore-adopt-house-rules` exists, an adoption is under way: switch to it, and resume at the first step its commits don't cover. Otherwise, branch from the freshly fetched base, with nothing uncommitted apart from the installed kit, and remove any `custom/` files left from another repository, so none is read as this one's.

Draft each file, show it, and commit it on the human's yes before drafting the next. The first commit adds the kit itself with `commit-areas.md`, so the kit's own area is registered in the commit that first uses it. That commit holds more files than [Commits](../../rules.md#commits) allows, because the kit is reviewed as one unit; say so before making it, and settle any disagreement about the commit format first. Each commit runs the repository's Fast checks, and if one rejects the kit's own files, the human decides what to do.

1. **`commit-areas.md`:** a table of Area and Use for, from the history's prefixes and the code's folders. A type such as `feat` isn't an area, though a scope is close to one. One area, such as `house-rules`, covers the kit and the pointer block. A spelling the history uses but the list retires is named under the table, with its replacement.
2. **`risk-zones.md`:** a table of Area, Zone and Why, each zone decided as [Deciding a zone](../../rules.md#deciding-a-zone) says. The human confirms where the line between red and yellow falls.
3. **`checks.md`:** a table of Tier, Budget and Checks, with the commands for all three tiers in [Testing](../../standards.md#testing), each budget taken from recent times with room to grow.

## 3. Point the instruction files at the kit

Add this block above everything else in each instruction file of an agent tool the team uses, unless the file already has it. When the repository has no instruction file at all, create one for each tool the team uses, holding just the block, or `AGENTS.md` if the team names none. List for the human a tool with no instruction file yet, a file one person keeps outside version control, and a file for a tool no one uses any more.

```markdown
<!-- house-rules:start -->
This repository follows house-rules. At the start of every session, read `house-rules/README.md` and follow it. Where this file and house-rules disagree, ask before acting.
<!-- house-rules:end -->
```

Then list each place the repository's own rules disagree with the kit, quoting both sides, for the human to settle, and change nothing else at the root. A rule specific to this repository can go in a new file in `custom/`.

## 4. Create the zone labels

On the human's yes, create whichever of these don't exist yet, then list every label to check all three are there:

| Label | Colour | Description |
|---|---|---|
| `zone: green` | `0E8A16` | Delegated |
| `zone: yellow` | `FBCA04` | Delegated; the commit plan is approved before building |
| `zone: red` | `B60205` | Paired |

## 5. Mark the repository adopted

Draft `about.md` last, as its own commit, once everything else is in place. The adoption check trusts this file, so it appears only when the other `custom/` files are this repository's. It names the repository's `owner/name`, the base branch, the tracker and whether it has labels, and any other branch an agent must know about, such as one that deploys to production.

```markdown
- **Repository:** `owner/name`, as its `origin` remote names it, or its `upstream` remote in a fork
- **Base branch:** `main`, the branch pull requests target
- **Tracker:** GitHub issues, with labels
```

## 6. Hand over

Hand the branch to `review-code`, then to `open-pr`. The adoption has no issue, so this skill is its brief, and its steps stand in for an issue's checklist. Findings are answered here, paired. The pull request is titled `Chore: Adopt house-rules`, with no `Closes` line. Once it is merged, offer to triage the open issues without a zone, through `plan-work`.

## Updating the kit

`hrules update`, run from a clone of the newer kit, replaces every file in `house-rules/` except `custom/`, and removes any file the newer kit retired, so nothing retired is still read. Edits made to the kit's own files here are lost, so a rule specific to this repository belongs in `custom/`. Review the update's diff with the human, and bring each instruction file's pointer block in line with [step 3](#3-point-the-instruction-files-at-the-kit). The update is one commit, however many files it touches, because a kit split across commits would mix two versions; say so before making it.

## On GitHub

`<base>` is the base branch the survey found.

| Step | Command |
|---|---|
| The repository's `owner/name` | `git remote get-url origin`, or `upstream` in a fork |
| The default branch | `gh repo view --json defaultBranchRef -q .defaultBranchRef.name` |
| The branches recent pull requests target | `gh pr list --state all --limit 10 --json baseRefName` |
| The CI workflows | `ls .github/workflows` |
| Recent CI runs, then one run's job times | `gh run list --limit 5`, then `gh run view <run-id>` |
| Fetch, then branch from the base | `git fetch origin`, then `git switch --no-track -c chore-adopt-house-rules origin/<base>` |
| Create a zone label | `gh label create "zone: yellow" --color FBCA04 --description "Delegated; the commit plan is approved before building"` |
| Check the labels | `gh label list --limit 100` |

How often each prefix is used, and when one was last used:

```sh
git log --no-merges --format=%s | sed -n 's/^\([A-Za-z0-9-]*\)[(:].*/\1/p' | sort | uniq -c | sort -rn
git log --no-merges -1 --format=%cs -E --grep='^<prefix>[(:]'
```
