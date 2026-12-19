---
name: adopt-kit
description: Set house-rules up in a repository it has been copied into (survey the repository without changing it, draft its own custom/ files one at a time for the human to approve, point its instruction files at the kit, and create the zone labels), ending on a branch ready for review. Use when the adoption check finds the kit isn't adopted, when the human asks to adopt the kit, or when an installed kit is updated.
---

# Adopt the kit

**Starts from:** the adoption check, when `custom/about.md` is missing or names another repository, the human asking to adopt the kit, or the report of `hrules update`, for [Updating the kit](#updating-the-kit).
**Hands to:** [`review-code`](../review-code/SKILL.md), and once the adoption is merged, [`triage-issues`](../triage-issues/SKILL.md) for the open issues without a zone.

This skill is always paired. Everything it writes describes the repository, and only the human can confirm the description is right. Besides committing the kit itself, it changes nothing outside `custom/`, the pointer block in the instruction files and the zone labels. It creates instruction files only when the repository has none, so the pointer has a place.

## 1. Read the kit

Read the whole kit, starting at the [router](../../README.md). The drafts follow [Risk](../../rules/risk.md), [Commits](../../rules/commits.md) and [Testing](../../standards/testing.md), and step 4 compares every rule in the kit with the repository's own.

## 2. Survey the repository

The survey only reads: it installs nothing, runs none of the repository's checks without a yes, commits nothing and creates nothing.

- **Its remote and tracker:** the repository's `owner/name`, as the `origin` remote's URL gives it, or the `upstream` remote's in a fork, the base branch that pull requests target, and the labels the tracker already has. The base branch is usually the default branch, and recent pull requests show whether it is.
- **Its history:** every commit message, with how often each prefix is used and when it was last used, so an older spelling still in use isn't missed. Note the format too, such as a type like `feat` with a scope in brackets, or a trailer a check requires.
- **Its code:** the folders and what lives in each, and the parts that hold records, money or access, or that are hard to undo.
- **Its checks:** the CI workflows, the scripts, and the test, lint and scan commands the README gives, with how long each takes, from recent CI runs. A check run here to time it is shown to the human first and run only on a yes, and the Extended tier is never run.
- **Its working rules:** the instruction files at the root, such as `AGENTS.md` and `CLAUDE.md`, and any other file that sets rules for the work, such as the README, a contributing guide or a pull request template. Ask which agent tools the team uses, since each reads its own instruction file.

## 3. Draft `custom/`, one file at a time

First, check whether an adoption is under way. If the branch `chore-adopt-house-rules` already exists, switch to it, and resume at the first step its commits don't yet cover. Step 5 is safe to repeat, because it creates only the labels that are missing, and before step 4 raises a disagreement again, the tracker is checked for an issue already filed for it.

*Known as: checkpoint and restart. A long job resumes from its last checkpoint, and here each commit is one.*

Otherwise, fetch, then branch from the freshly fetched base branch, with nothing uncommitted apart from the copied kit. Any `custom/` files left from another repository are removed first, so none of them is ever read as this one's. Draft each file, show it, wait for the human's yes, and commit it before drafting the next.

The first commit adds the kit itself together with `commit-areas.md`, so the kit's own area is registered in the commit that first uses it. That commit holds more files than [Commits](../../rules/commits.md#size) allows, and the human hears why before it's made: the kit is copied in whole and reviewed as one unit. Any disagreement about the commit format is settled before it, since every adoption commit uses that format. If the kit is already committed, the first commit holds only `commit-areas.md`. Each commit runs the repository's Fast checks, and if one rejects the kit's own files, the human decides how to handle it.

Each file is short, and its shape is the one below.

1. **`commit-areas.md`:** a table of Area and Use for, from the prefixes already in the history and the folders of the code. A type such as `feat` or `fix` isn't an area, though a scope in brackets is close to one. One area covers the kit itself and the pointer block, such as `house-rules`, and the adoption's own commits use it. A spelling the history uses but the list retires is named under the table, with the area that replaces it.
2. **`risk-zones.md`:** the table [The repository's list](../../rules/risk.md#the-repositorys-list) describes, with each zone decided as in [Deciding a zone](../../rules/risk.md#deciding-a-zone). The human confirms where the line between red and yellow falls.
3. **`checks.md`:** a table of Tier, Budget and Checks, with the commands for the Fast, Full and Extended tiers, following [Tiers](../../standards/testing.md#tiers). All three tiers are defined, even when two run the same command or one has no checks yet. Each budget comes from the tier's recent times, with room to grow.

## 4. Point the instruction files at the kit

- **Add the pointer block where it's missing,** above everything else in each existing instruction file of an agent tool the team uses. When the repository has no instruction file at all, create the instruction file of each agent tool the team uses, each holding just the block, or `AGENTS.md` if the team names none, so every session after the merge finds the kit. Either way it is shown and committed on the human's yes, like every other file. A file that already has the block is left alone, so adopting twice adds nothing. A tool the team uses with no instruction file yet, a file one person keeps outside version control, and a file for a tool no one uses any more are each listed for the human.

  ```markdown
  <!-- house-rules:start -->
  This repository follows house-rules. At the start of every session, read `house-rules/README.md` and follow it. Where this file and house-rules disagree, ask before acting.
  <!-- house-rules:end -->
  ```

- **List each disagreement, and change nothing else at the root.** Quote both sides of each place where the repository's working rules disagree with the kit, and the human settles each one. A rule specific to this repository can go in a new file in `custom/`, which the router reads with the profiles. Any other change, to an instruction file or to the kit itself, is the human's to make, or an issue they approve.

*Known as: a [single source of truth](https://en.wikipedia.org/wiki/Single_source_of_truth). Each tool reads its own instruction file, and every file points to the same kit, so no copy can drift from the others.*

## 5. Create the zone labels

On the human's yes, create any of the three labels that don't exist yet:

| Label | Colour | Description |
|---|---|---|
| `zone: green` | `0E8A16` | Delegated |
| `zone: yellow` | `FBCA04` | Delegated; the commit plan is approved before building |
| `zone: red` | `B60205` | Paired |

Then list every label to check all three exist. A filtered search can miss a label created moments before.

On a tracker without labels, the zone is recorded as [Risk](../../rules/risk.md#deciding-a-zone) says, and no custom fields are used.

## 6. Mark the repository adopted

Draft `about.md` last, as its own commit, once everything before it is in place. It has a line each for the repository's `owner/name`, the base branch pull requests target, and the tracker, with whether it has labels. Any other branch an agent must know about, such as one that deploys to production, gets a line too.

```markdown
- **Repository:** `owner/name`, as its `origin` remote names it, or its `upstream` remote in a fork
- **Base branch:** `main`, the branch pull requests target
- **Tracker:** GitHub issues, with labels
```

The adoption check trusts this file: once it names this repository, every new session reads the other `custom/` files as this one's, so it appears only when they are.

*Known as: a commit marker. A batch job writes its success marker only after every output is in place, so a reader that sees the marker can trust the rest.*

## 7. Hand over

The adoption is a change like any other: hand the branch to `review-code`, then to `open-pr`. It has no issue, so this skill is its brief. The review checks the branch against its steps, which stand in for an issue's checklist in the Definition of Done. Findings are answered here, paired, the way `implement-issue` answers them, and the pull request is titled `Chore: Adopt house-rules`, with no `Closes` line. Once it is merged, offer `triage-issues` for the open issues without a zone.

## Updating the kit

`hrules update`, run from a clone of the newer kit, replaces every file in `house-rules/` except `custom/`, which belongs to this repository, and removes a file the newer kit no longer has, so nothing retired is still read. Edits made to the kit's own files here are lost in an update, so a rule specific to this repository goes in `custom/`. Review the update's diff before committing it, like any other change. The update is one commit, however many files it touches, because a kit split across commits would leave some of them holding half of each version; that commit holds more files than [Commits](../../rules/commits.md#size) allows, and the human hears why before it's made.

When the newer kit's pointer block, shown in [step 4](#4-point-the-instruction-files-at-the-kit), differs from the block in the instruction files, bring each file's block in line, in the same commit as the update, so every session reads the newer pointer.

## On GitHub

`<base>` is the base branch the survey found.

| Step | Command |
|---|---|
| The repository's `owner/name` | `git remote get-url origin`, or `upstream` in a fork |
| The default branch | `gh repo view --json defaultBranchRef -q .defaultBranchRef.name` |
| The branches recent pull requests target | `gh pr list --state all --limit 10 --json baseRefName` |
| How often each prefix is used, and when one was last used | the two commands below the table |
| The CI workflows | `ls .github/workflows` |
| Recent CI runs, then one run's job times | `gh run list --limit 5`, then `gh run view <run-id>` |
| Fetch, then branch from the base | `git fetch origin`, then `git switch --no-track -c chore-adopt-house-rules origin/<base>` |
| Create a zone label | `gh label create "zone: yellow" --color FBCA04 --description "Delegated; the commit plan is approved before building"` |
| Check the labels | `gh label list --limit 100` |

```sh
git log --no-merges --format=%s | sed -n 's/^\([A-Za-z0-9-]*\)[(:].*/\1/p' | sort | uniq -c | sort -rn
git log --no-merges -1 --format=%cs -E --grep='^<prefix>[(:]'
```
