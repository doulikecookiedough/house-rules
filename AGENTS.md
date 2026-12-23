This repository is House Rules, and it follows its own conventions: at the start of every session, read `README.md` and follow it. Where this file and the README disagree, ask before acting. Here the working tree's `README.md` and `skills/` govern, even when your user-level instructions point at another clone of House Rules, since this is where the house rules change.

- **Base branch:** `main`, the branch pull requests target.
- **Releases:** every merge into `main` is a release, since people use House Rules from a clone of `main`, with no tags or notes.

## Checks

| Tier | Budget | Checks |
|---|---|---|
| **Fast** | one minute | every relative link points at a file that exists, and every `#anchor` matches a heading in it; every Mermaid diagram parses; the scenario script parses, with `sh -n tests/scenarios.sh`, and every scenario builds with a stand-in `claude` on the `PATH` that prints `{"type":"result","result":"stub"}`, which starts no session |
| **Full** | five minutes | the fast checks, plus every external link responds |
| **Extended** | about fifteen minutes and eight agent sessions for each pass of the set | the scenarios in `tests/scenarios.md`, with `sh tests/scenarios.sh`, after a change to `README.md` or `skills/`, run only with the human's OK on the sessions; they need the `claude` CLI signed in, and pass when every behaviour that counts holds on each of four passes; a varying behaviour that holds less often than `tests/scenarios.md` records gets more passes, and fails if over them it still holds clearly less often, since that rate is the house rules' before the change |

The checks are run by hand until they are scripted.

## Commit areas

| Area | Use for |
|---|---|
| `instructions` | `AGENTS.md` and any other agent instruction file at the repository root |
| `landing` | `README.md`, `CONTRIBUTING.md` and `LICENSE`: the one page, the contributing guide and the license |
| `layout` | Moving, renaming or removing files and folders across the repository |
| `lessons` | `LESSONS.md` at the repository root |
| `skills` | `skills/`, its guidelines included |
| `tests` | `tests/` at the repository root: the scenarios |

Older history also uses areas this list retires: `bin`, for the installer House Rules no longer has; `router`, for the old agents' README, since merged into `README.md`; `custom`, `profile`, `rules`, `standards` and `templates`, for files since folded into the README, `skills/` and this file; and before them `project`, `profiles`, `docs` and `collaboration`.

## Risky parts

Nothing in this repository is red: it holds no records, money or access.

| Part | Zone | Why |
|---|---|---|
| `README.md` and `skills/` | Yellow | Changes how every agent behaves |
| `AGENTS.md` and any other agent instruction file at the repository root | Yellow | Points every agent at the README, and holds this repository's facts |
| `LICENSE` | Yellow | Sets what everyone who uses House Rules may do |
| `tests/` | Green | Nothing outside this repository runs it |
| `CONTRIBUTING.md` and `LESSONS.md` | Green | Written for people; no agent acts on them |
