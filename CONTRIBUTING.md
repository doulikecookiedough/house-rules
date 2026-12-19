# Contributing

House-rules lives at [github.com/doulikecookiedough/house-rules](https://github.com/doulikecookiedough/house-rules). A repository that adopted the kit holds a copy of it, so a change to the kit itself is proposed here, not in that copy.

## Proposing a change

A change starts as an issue, in the kit's own [issue shape](house-rules/templates.md#issue): what exists today, why it needs to change, and what changes, followed by one checklist of the work. A change to how agents behave needs a reason, and the best reason is something that went wrong without it, recorded in [`LESSONS.md`](LESSONS.md).

The kit holds only what a capable agent wouldn't do without being told. Ordinary good practice is left to the agent, so a proposal that restates it is likely to be declined.

## Building and reviewing a change

This repository follows its own kit, so a change is built the way the kit describes: [`plan-work`](house-rules/skills/plan-work/SKILL.md) shapes it into an issue, [`implement-issue`](house-rules/skills/implement-issue/SKILL.md) builds it one commit at a time, [`review-code`](house-rules/skills/review-code/SKILL.md) has a second agent or person review it, and [`open-pr`](house-rules/skills/open-pr/SKILL.md) opens the pull request. The repository's own commit areas, risk zones and checks are in [`house-rules/custom/`](house-rules/custom/about.md).

Before every commit, the fast checks in [`custom/checks.md`](house-rules/custom/checks.md) pass: the links, the Mermaid diagrams, and the tests for `hrules`:

```sh
sh tests/install.sh
sh tests/update.sh
```

The maintainer reviews every pull request and merges it.
