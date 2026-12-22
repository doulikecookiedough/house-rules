# Contributing

House Rules lives at [github.com/doulikecookiedough/house-rules](https://github.com/doulikecookiedough/house-rules). Everyone uses House Rules from a clone of this repository, so a change to the house rules is proposed here.

## Proposing a change

A change starts as an issue, in the house rules' own [issue format](skills/plan-work/SKILL.md#the-issue): what exists today, why it needs to change, and what changes, followed by one checklist of the work. A change to how agents behave needs a reason, and the best reason is something that went wrong without it, recorded in [`LESSONS.md`](LESSONS.md).

The house rules hold only what a capable agent wouldn't do without being told. Ordinary good practice is left to the agent, so a proposal that restates it is likely to be declined.

## Building and reviewing a change

This repository follows its own house rules, so a change is built the way they describe: [`plan-work`](skills/plan-work/SKILL.md) shapes it into an issue, [`implement-issue`](skills/implement-issue/SKILL.md) builds it one commit at a time, [`review-code`](skills/review-code/SKILL.md) has a second agent or person review it, and [`open-pr`](skills/open-pr/SKILL.md) opens the pull request. The repository's own checks, commit areas and risky parts are in [`AGENTS.md`](AGENTS.md).

Before every commit, the fast checks in [`AGENTS.md`](AGENTS.md#checks) pass.

Develop House Rules in a clone of its own, separate from the one your agent uses, so a change that hasn't merged never reaches your projects.

The maintainer reviews every pull request and merges it.

A contribution is accepted under House Rules' own license, [MIT No Attribution](LICENSE).
