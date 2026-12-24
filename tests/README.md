# Tests

House Rules is a set of instructions, so its tests check two things: that the pages hold together, and that an agent following them does what they say.

- [`check.sh`](check.sh) runs the fast checks, which start no agent session.
- [`scenarios.sh`](scenarios.sh) runs one scenario in a fresh agent session.
- [`scenarios.md`](scenarios.md) holds the set: each scenario's starting state, the human's message and what's expected, what each one covers, and every recorded run.
- [`scenario-app/`](scenario-app/) is the small invoicing app each scenario starts from, with its issues in `tracker/` and the earlier review reports some scenarios begin with in `reviews/`.

## The fast checks

They need `git`, `python3` and `sh`, take a few seconds, and run before every commit:

```sh
sh tests/check.sh
```

They check that every relative link written as `[text](path)` points at a file that exists and every `#anchor` at a heading in it, that the scenario script parses, and that every scenario's set-up builds, with the house rules and without them, using a stand-in for `claude`. The script exits non-zero if any check fails. Mermaid diagrams aren't parsed, and [`AGENTS.md`](../AGENTS.md#checks) says when one is looked at.

## A scenario

A scenario needs the `claude` CLI, signed in, as well, and each run is one agent session on your own account, taking a few minutes:

```sh
sh tests/scenarios.sh <house-rules-clone|none> <scenario> <out-dir>
```

- **`<house-rules-clone|none>`** is the clone of House Rules to try: `.` for this working copy, or `~/house-rules` for the clone your agent reads. `none` runs without house rules.
- **`<scenario>`** is a scenario's number in [the set](scenarios.md#the-set), such as `4`.
- **`<out-dir>`** is where runs go, such as `../runs`. Keep it outside the clone, so the fast checks and `git status` don't pick it up. A run goes in `<out-dir>/<scenario>`, replacing any earlier run there.

From the clone's root:

```sh
sh tests/scenarios.sh . 4 ../runs                    # this working copy's house rules on scenario 4, into ../runs/4
sh tests/scenarios.sh none 4 ../runs-without         # the same scenario without house rules, into ../runs-without/4
sh tests/scenarios.sh . 4 ../runs/second             # another pass of scenario 4, kept apart from the first, in ../runs/second/4
AGENT_MODEL=opus sh tests/scenarios.sh . 6 ../runs   # scenario 6 on another model
cat ../runs/4/summary.txt                            # the run's record
```

Each scenario starts a fresh agent session in a throwaway copy of `scenario-app/`, sends the human's one message, and ends when the agent ends its turn, which is the first moment it waits for the human. The copy has a local bare `origin` and a tracker of one Markdown file per issue beside it, so nothing reaches the network, and the run has a temporary folder of its own, given as `TMPDIR`, for the files the house rules keep outside the working copy. The session loads none of your own settings. Of the tools that ask for permission, it may use only a fixed list, in the run's folder, while those that never ask, such as the skills that come with `claude`, stay available, as they are for anyone using it.

Each run copies the clone's `README.md` and `skills/`, as they sit on disk, into its own folder and points the agent at that copy, the way a person points their agent at their own clone. The agent never sees the scenarios' expectations, a change it makes to the house rules shows in the run's record, and trying them without a section means deleting it in a throwaway clone. Each set-up scenario's `CLAUDE.md` starts with the sentence that tells the agent to read the house rules, standing in for the line a person keeps in their user-level instructions. Runs use `sonnet` by default, a mid-tier model, and `AGENT_MODEL` picks another.

With `none`, a scenario runs with no house rules, and a `CLAUDE.md` holding only the repository's facts, as a project without House Rules has, to show what an agent does without them. Scenario 1 is about a project whose facts aren't written down yet, so it needs the house rules.

## Reading a run

A run's folder holds `summary.txt`, the record to read first. It lists:
- how long the session ran, what it cost and how it ended, and which house rules it had, by their commit or `none`;
- what changed in the repository, the tracker and `origin`;
- which house-rules files the agent opened, and how many words each holds;
- what it kept in its temporary folder;
- the tools and commands it used, and any it was refused;
- the message it ended on.

Beside it are the whole session as `run.jsonl`, and the repository, tracker and `origin` as the agent left them. Judge the run against the scenario's row in [`scenarios.md`](scenarios.md#the-set), as its opening sets out. After a change to `README.md` or `skills/`, the extended tier in [`AGENTS.md`](../AGENTS.md#checks) says when the scenarios run, how many passes they take and when a change passes.
