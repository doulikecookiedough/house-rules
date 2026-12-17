# Commits

These rules apply to everyone who commits to the repository, human or agent.

## When to commit

- **Plan the commits before building.** List the commits a piece of work needs, then build only the next one. Never build wide and split the result afterwards.
- **Commit each piece as soon as it is done** and its checks pass. Finished work never piles up uncommitted.
- **Never start new work on top of uncommitted work.** Commit it, or discard or set it aside with the human's agreement, first.
- **Every commit leaves the code working.** Its tests and linters pass, so any commit can be checked out, reverted or bisected on its own. *Known as: atomic commits, which make [`git bisect`](https://git-scm.com/docs/git-bisect) useful.*

## Size

- **One concern per commit.** Tests go in the same commit as the code they test.
- **One area per commit.** A commit that touches several areas usually holds several concerns. When one change needs follow-on edits elsewhere, such as links to a new file, the change lands first and each follow-on gets its own commit. The one exception is registering a new area: it goes in the commit that first uses it.
- **Five files is the limit.** Aim for two to four. A change, its test, a fixture and a migration already make four. A commit that needs six or more usually holds two concerns.
- **More than five files needs a reason,** given to the human before committing when paired, and in the pull request when delegated. Good reasons include a rename that touches many files, a move, or generated files that must change together.

## Format

```
area: description (#issue)
```

- **One line,** with no body and no trailers.
- **The area** comes from the repository's list, in `custom/commit-areas.md`.
- **The description** starts with a lowercase verb saying what the commit does: add, fix, remove, rename, move, and so on.
- **The issue number** ends the line when the work belongs to an issue.

```
models: validate the invoice total (#42)
views: show the uploaded logo on the settings page (#42)
layout: move the kit into a house-rules folder
```

## Areas

The area names the part of the codebase a commit changes, usually a layer or a folder. Each repository keeps its areas in a fixed list, and a commit uses an area from that list, spelled exactly as it appears there.

When no area fits, work through these steps in order:

1. **Check whether the commit should be split.** A change that fits no area often spans two.
2. **Use the closest existing area** if it genuinely fits. Never use a new spelling of an existing one.
3. **Add a new area** only if the change belongs to a genuinely new part of the codebase. Add it to the list in the same commit, so the list and the history never disagree, and flag it to the human: before committing when paired, and in the pull request when delegated.

There is no catch-all area such as `misc`. A catch-all grows until half the history lives in it.

*Known as: a [controlled vocabulary](https://en.wikipedia.org/wiki/Controlled_vocabulary), a fixed set of terms that grows only on purpose.*
