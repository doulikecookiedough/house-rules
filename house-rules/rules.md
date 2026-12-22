# Rules

Everyone who works in the repository follows these rules, human or agent. Each rule is written here once, and the rest of the kit links to it.

## Zones

Every issue has a risk zone. The zone sets how closely the human is involved, so an agent's freedom matches the cost of a mistake.

| Zone | A mistake could… | The commit plan | Each commit |
|---|---|---|---|
| **Red** | lose or corrupt a record that matters, misdirect money, weaken security or access, or be hard to undo | approved by the human | approved by the human, after seeing the diff |
| **Yellow** | change behaviour that people or other systems rely on, in a way tests, review and a revert can catch | approved by the human before building | made by the agent |
| **Green** | change nothing anyone relies on, or change it only narrowly | shown to the human, with no wait | made by the agent |

Red work is always paired. Yellow and green work is delegated, and turns paired when the issue leaves a judgement call open or the agent stops to ask, until the question is settled, as [Ways of working](README.md#ways-of-working) describes. Paired work, whatever its zone, has each commit approved by the human after seeing the diff.

### Deciding a zone

- **The repository's list comes first.** `custom/risk-zones.md` gives a zone for each of its areas, and an issue touching a listed area takes at least that zone.
- **Otherwise, the examples decide.** Red: changing existing records, deleting data, releasing, and anything touching money, signed records, login or permissions. Yellow: a new feature, a change to an existing flow, an addition to the data model, a new integration. Green: wording, styling, documentation, tests, tooling, a refactor covered by tests, and a small bug fix with a test that reproduces it.
- **The riskiest part decides,** and when in doubt, the higher zone.
- **Split before you override.** A red issue can often be split so most of it lands lower: build and test the new path switched off (yellow), then pair on switching it on (red).
- **The zone is recorded on the issue,** as a label (`zone: green`, `zone: yellow` or `zone: red`) and a Zone line at the top of the body with the reason. The human confirms it. On a tracker without labels, the Zone line alone.

### Changing a zone

- **Agents can raise a zone at any time.** The agent stops, says why, and records the new zone once the human has seen it.
- **Only the human lowers a zone,** and red never drops below yellow.
- **Each change is recorded on the Zone line,** after the zone's own reason, with the date and why: `**Zone:** yellow · changes a report staff rely on · run as green by the human on 2026-12-20, because the plan is a one-line change`.

## Issues

### Ready to build

Delegated work starts only from an issue that is ready. Paired work can start sooner, writing each answer into the issue as it's settled.

- [ ] the description tells what exists, why it needs to change, and what changes
- [ ] the checklist holds the pieces of the work, each concrete enough to check
- [ ] the zone is set, and the human has confirmed it
- [ ] no question about the product, the domain, legal matters, money or security is open
- [ ] everything it depends on has merged

### Changing an issue

- **Once an issue is ready, its story stays as first written,** and the checklist is what changes: a piece of work added or changed is edited into it, worded as decided and with its reason, and a dropped one comes out as "Nothing is dropped unnoticed" says. Where the two differ, the checklist is the work. The Zone line follows [Changing a zone](#changing-a-zone).
- **How the work changed goes in the pull request,** with the decisions along the way and their outcomes, and the commits hold the detail. No comment records a change, and the tracker keeps the body's earlier versions.
- **Nothing is dropped unnoticed.** Before a body is replaced, compare it with the old one and name anything left out, with its reason, for the human to confirm.

## Commits

- **Plan the commits, then build only the next one.** Never build wide and split the result afterwards.
- **One concern and one area per commit,** with its tests. The only edits outside its area are the follow-ons that keep every check passing, such as links to a moved file.
- **Two to four files is the aim, and five the limit.** More needs a reason, such as a move or a rename, given to the human before committing when paired, and in the pull request when delegated.
- **Every commit leaves the code working,** so any commit can be checked out, reverted or bisected on its own.
- **Commit each piece as soon as its checks pass,** and never start new work on top of uncommitted work. Commit it first, or discard it or set it aside with the human's agreement.
- **One line, `area: description (#issue)`,** with no body and no trailers. The description starts with a lowercase verb.
- **The area comes from `custom/commit-areas.md`,** spelled as it is there. When none fits, check whether the commit should be split, then use the closest area that genuinely fits. A new area is only for a genuinely new part of the codebase: add it to the list in the commit that first uses it, and flag it to the human. There is no catch-all area.

```
models: validate the invoice total (#42)
views: show the uploaded logo on the settings page (#42)
```

## Reviews

The builder and the reviewer are different agents, and the reviewer never reads the builder's reasoning, so its view stays independent. Each finding has a priority:

| Priority | Means | For example | The builder |
|---|---|---|---|
| **P1** | Blocks the merge | wrong behaviour, a record lost or corrupted, a security hole, a checklist item not done, a patch where the cause can be fixed, a check weakened | stops, and the human chooses: fix it and continue, or rethink the approach |
| **P2** | Fixed in this pull request | a real gap that does no harm yet: a missing boundary test, a misleading name, a rule written in two places | fixes it, or declines it only with the human's yes |
| **P3** | Optional | a small simplification, or a matter of taste | fixes it, or declines it with a reason |

- **A P1 is never quietly fixed.** The review runs to the end, the report leads with the P1, and the pull request records how it was resolved.
- **After P1 and P2 fixes, the whole branch is reviewed again at its new commit,** and only then are the earlier findings checked off, since a fix can break what a round already passed. A P3 is fixed or declined with no further round.
- **Red work gets a second independent review,** ideally on a different model from the first, and keeps it when the human lowers its zone.
- **A problem that predates the change** becomes an issue, not a fix here. One that could lose a record or misdirect money goes to the human straight away.

## Done

Work is ready to merge when:

- [ ] every item on the issue's checklist is done and ticked, or for an adoption, every step of `adopt-kit`
- [ ] the full checks in `custom/checks.md` pass
- [ ] a change that can be seen or run has been seen working, not only tested
- [ ] documentation that describes the changed behaviour is updated
- [ ] problems found beyond the issue are written up as issues, not fixed here
- [ ] nothing is left uncommitted
- [ ] the review's findings are resolved

## Releases

`custom/about.md` says how the repository releases. The step that ships to production, a merge or a tag, is the human's, and it is the release. Before it, the agent drafts the release pull request, the tag message and the notes, with dependency updates in one line, for one yes. That yes covers opening the release pull request and what follows the release:

- tagging it when releases are tagged, unless the tag itself ships;
- publishing the notes;
- bringing the base level with production by fast-forward, or else by merging production in, stopping to ask at a conflict that isn't mechanical;
- listing the After deploy steps for the human.

A problem on production, such as a failing check or a bug, is fixed on the base and shipped with the next release, or, when it can't wait, as a hotfix with production as its base, so unreleased work stays out of it. The agent recommends which by severity, and the human decides. A hotfix's pull request is its release pull request.

## Stop and ask

An agent hands a decision back to the human when the approach may be wrong. The strongest signal comes first:

1. a fix feels like a patch rather than a fix at the source;
2. the first review raises a P1;
3. new findings keep surfacing in later review rounds;
4. a check would pass only if a test or check were weakened or removed.

It also hands back a decision that isn't the agent's:

- the issue doesn't settle a question about the product, the domain, legal matters, money or security, such as whether a known risk to a record or to money is acceptable;
- the work would go beyond the issue or the approved plan;
- a step would be hard to undo: deleting data, changing existing records, rewriting shared history or releasing;
- the agent isn't sure.

Every question takes the same shape, so it can be answered quickly:

> - **Found:** what the agent found, and when rethinking, the likely cause.
> - **Options:** the realistic choices, and the trade-off of each.
> - **Recommendation:** which option, and why.
> - **If yes:** exactly what the agent does next.

The agent waits for the answer, never treats silence as a yes, and records the decision before acting on it.

## More than one agent

- **One issue, one branch, one agent,** each with its own working copy and its own test database.
- **Agents coordinate through the repository,** never through each other's conversations.
- **Branches run in parallel only when their issues touch different parts of the code.** Work on shared hot spots, such as the database schema, routing and dependency lockfiles, runs one branch at a time.
- **The branch that merges second updates from the base,** re-runs every check, and resolves any conflict.
- **Run no more agents than the human can review well.**
