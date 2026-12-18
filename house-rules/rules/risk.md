# Risk

Every issue has a risk zone: green, yellow or red. The zone sets how closely the human is involved, so that an agent's freedom matches the cost of a mistake.

## The zones

| Zone | A mistake could… | Way of working |
|---|---|---|
| **Red** | lose or corrupt a record that matters, misdirect money, weaken security or access, or be hard to undo | Paired |
| **Yellow** | change behaviour that people or other systems rely on, in a way that tests, review and a revert can catch and undo | Delegated, with the commit plan approved before building |
| **Green** | change nothing anyone relies on, or change it only narrowly | Delegated |

Examples:

- **Red:** changing existing records, deleting data, releasing, and anything touching money, signed records, login or permissions.
- **Yellow:** a new feature, a change to an existing flow, an addition to the data model, a new integration.
- **Green:** wording, styling, documentation, tests, tooling, a refactor covered by tests, and a small bug fix with a test that reproduces the bug.

The ways of working are described in [collaboration](../collaboration.md#ways-of-working).

## Deciding a zone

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

## Changing a zone

- **Agents can raise a zone at any time.** An agent that finds red work inside a green issue stops and hands the decision back.
- **Only the human lowers a zone.**
- **Red never drops below yellow.** At the very least, the human approves the plan.
- **Every change is recorded on the issue's Zone line,** with the date and the reason. The zone's own reason stays, so both can be judged later. For example: `**Zone:** yellow · changes a report staff rely on · run as green by the human on 2026-12-20, because the plan is a one-line change`.
- **Overrides are evidence.** A kind of work that keeps going well when run below its zone is a candidate for a lower zone, and builds the track record that [autonomous work](../collaboration.md#autonomous-work) requires.

*Known as: the [principle of least privilege](https://en.wikipedia.org/wiki/Principle_of_least_privilege). Anyone can give up access, but only an authority can grant more.*

## Split before you override

A red issue can often be split so that most of its work lands in a lower zone, leaving a small red slice to pair on. For example, build and test a new code path while it is switched off (yellow), then pair on the small change that switches it on (red). Splitting shrinks the risk, while an override only accepts it, so splitting comes first.

*Known as: a [feature toggle](https://martinfowler.com/articles/feature-toggles.html), or a dark launch.*

## The repository's list

`custom/risk-zones.md` has one row per area, usually a part of the code named by its paths, with its zone and the reason. These areas follow what the code does, so they can cut across the commit areas:

| Area | Zone | Why |
|---|---|---|
| Signed records and how they render: `documents/` | Red | A mistake changes a legal record |
| Settings pages: `settings/` | Yellow | People rely on how they behave |
| Marketing copy: `site/` | Green | Changes wording only |
