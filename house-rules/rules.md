# Rules

Everyone who works in the repository follows these rules, human or agent.

## Risk

Every issue has a risk zone: green, yellow or red. The zone sets how closely the human is involved, so that an agent's freedom matches the cost of a mistake.

### The zones

| Zone | A mistake could… | Way of working |
|---|---|---|
| **Red** | lose or corrupt a record that matters, misdirect money, weaken security or access, or be hard to undo | Paired |
| **Yellow** | change behaviour that people or other systems rely on, in a way that tests, review and a revert can catch and undo | Delegated, with the commit plan approved before building |
| **Green** | change nothing anyone relies on, or change it only narrowly | Delegated |

Examples:

- **Red:** changing existing records, deleting data, releasing, and anything touching money, signed records, login or permissions.
- **Yellow:** a new feature, a change to an existing flow, an addition to the data model, a new integration.
- **Green:** wording, styling, documentation, tests, tooling, a refactor covered by tests, and a small bug fix with a test that reproduces the bug.

The ways of working are described in [collaboration](collaboration.md#ways-of-working).

### Deciding a zone

```mermaid
flowchart TD
    costly{"Could a mistake be costly?<br/>Records, money, security, hard to undo"}
    behaviour{"Does it change behaviour<br/>people or systems rely on?"}
    red["Red: paired"]
    yellow["Yellow: plan approved first"]
    green["Green: delegated"]
    costly -- yes --> red
    costly -- no --> behaviour
    behaviour -- yes --> yellow
    behaviour -- no --> green
```

- **The riskiest part decides.** One red change makes the whole issue red, however small the rest of it is.
- **When in doubt, choose the higher zone.**
- **The repository names its areas.** Its list, in `custom/risk-zones.md`, gives the zone for each of its areas, and an issue touching a listed area takes at least that zone. The questions above decide anything the list doesn't cover.
- **The zone is proposed, recorded and confirmed.** For a new issue, `plan-work` proposes a zone, and `write-issue` records it on the issue as a label (`zone: green`, `zone: yellow` or `zone: red`), with the reason in the issue body. An issue that arrives any other way gets its zone from `triage-issues`. Either way, the human confirms the zone. On a tracker without labels, the zone is recorded in the body alone, and the steps that add a label are skipped.

### Changing a zone

- **Agents can raise a zone at any time.** An agent that finds red work inside a green issue stops and hands the decision back.
- **Only the human lowers a zone.**
- **Red never drops below yellow.** At the very least, the human approves the plan.
- **Every change is recorded on the issue's Zone line,** with the date and the reason. The zone's own reason stays, so both can be judged later. For example: `**Zone:** yellow · changes a report staff rely on · run as green by the human on 2026-12-20, because the plan is a one-line change`.
- **Overrides are evidence.** A kind of work that keeps going well when run below its zone is a candidate for a lower zone, and builds the track record that [autonomous work](collaboration.md#autonomous-work) requires.

*Known as: the [principle of least privilege](https://en.wikipedia.org/wiki/Principle_of_least_privilege). Anyone can give up access, but only an authority can grant more.*

### Split before you override

A red issue can often be split so that most of its work lands in a lower zone, leaving a small red slice to pair on. For example, build and test a new code path while it is switched off (yellow), then pair on the small change that switches it on (red). Splitting shrinks the risk, while an override only accepts it, so splitting comes first.

*Known as: a [feature toggle](https://martinfowler.com/articles/feature-toggles.html), or a dark launch.*

### The repository's list

`custom/risk-zones.md` has one row per area, usually a part of the code named by its paths, with its zone and the reason. These areas follow what the code does, so they can cut across the commit areas:

| Area | Zone | Why |
|---|---|---|
| Signed records and how they render: `documents/` | Red | A mistake changes a legal record |
| Settings pages: `settings/` | Yellow | People rely on how they behave |
| Marketing copy: `site/` | Green | Changes wording only |

## Commits

These rules apply to everyone who commits to the repository, human or agent.

### When to commit

- **Plan the commits before building.** List the commits a piece of work needs, then build only the next one. Never build wide and split the result afterwards.
- **Commit each piece as soon as it is done** and its checks pass. Finished work never piles up uncommitted.
- **Never start new work on top of uncommitted work.** Commit it, or discard or set it aside with the human's agreement, first.
- **Every commit leaves the code working.** Its tests and linters pass, so any commit can be checked out, reverted or bisected on its own. *Known as: atomic commits, which make [`git bisect`](https://git-scm.com/docs/git-bisect) useful.*

### Size

- **One concern per commit.** Tests go in the same commit as the code they test.
- **One area per commit.** A commit that touches several areas usually holds several concerns. When one change needs follow-on edits elsewhere, such as links to a new file, the change lands first and each follow-on gets its own commit. The one exception is registering a new area: it goes in the commit that first uses it.
- **Five files is the limit.** Aim for two to four. A change, its test, a fixture and a migration already make four. A commit that needs six or more usually holds two concerns.
- **More than five files needs a reason,** given to the human before committing when paired, and in the pull request when delegated. Good reasons include a rename that touches many files, a move, or generated files that must change together.

### Format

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

### Areas

The area names the part of the codebase a commit changes, usually a layer or a folder. Each repository keeps its areas in a fixed list, and a commit uses an area from that list, spelled exactly as it appears there.

When no area fits, work through these steps in order:

1. **Check whether the commit should be split.** A change that fits no area often spans two.
2. **Use the closest existing area** if it genuinely fits. Never use a new spelling of an existing one.
3. **Add a new area** only if the change belongs to a genuinely new part of the codebase. Add it to the list in the same commit, so the list and the history never disagree, and flag it to the human: before committing when paired, and in the pull request when delegated.

There is no catch-all area such as `misc`. A catch-all grows until half the history lives in it.

*Known as: a [controlled vocabulary](https://en.wikipedia.org/wiki/Controlled_vocabulary), a fixed set of terms that grows only on purpose.*

## Done

Work is done when it is ready to merge. This list is the bar every issue clears, whoever built it.

### Definition of Done

- [ ] every item on the issue's checklist is done, and ticked in the issue, or for an adoption, every step of `adopt-kit`
- [ ] the full checks pass, following [Testing](standards.md#testing) and the commands in `custom/checks.md`
- [ ] a change that can be seen or run has been seen working, not only tested
- [ ] documentation that describes the changed behaviour is updated
- [ ] problems found beyond the issue are written up as issues, not fixed here
- [ ] nothing is left uncommitted
- [ ] the code review's findings are resolved

An issue's checklist says what this piece of work must achieve. The Definition of Done is the bar all work clears, whatever it achieves.

`implement-issue` checks every item except the review before handing over to `review-code`. `open-pr` checks the whole list before a pull request is opened.

*Known as: a [Definition of Done](https://agilealliance.org/glossary/definition-of-done/).*
