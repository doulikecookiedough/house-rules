This repository is House Rules, and it follows its own conventions: at the start of every session, read `README.md` and follow it. Where this file and the README disagree, ask before acting.

- **Base branch:** `main`, the branch pull requests target.
- **Releases:** every merge into `main` is a release, since people use the kit from a clone of `main`, with no tags or notes.

## Checks

| Tier | Budget | Checks |
|---|---|---|
| **Fast** | one minute | every relative link points at a file that exists, and every `#anchor` matches a heading in it; every Mermaid diagram parses; the scenario script parses, with `sh -n tests/scenarios.sh` |
| **Full** | five minutes | the fast checks, plus every external link responds |
| **Extended** | about ten minutes and six agent sessions for each pass of the set | the scenarios in `tests/scenarios.md`, with `sh tests/scenarios.sh`, after a change to `README.md` or `skills/`, run only with the human's OK on the sessions; they need the `claude` CLI signed in, and pass when every behaviour that counts holds on each of four passes; a varying behaviour that holds less often than `tests/scenarios.md` records gets more passes, and fails if over them it still holds clearly less often, since that rate is the kit's before the change |

The checks are run by hand until they are scripted.

## Commit areas

| Area | Use for |
|---|---|
| `instructions` | `AGENTS.md` and any other agent instruction file at the repository root |
| `landing` | `README.md`, `CONTRIBUTING.md` and `LICENSE`: the one page, the contributing guide and the license |
| `layout` | Moving, renaming or removing files and folders across the kit |
| `lessons` | `LESSONS.md` at the repository root |
| `skills` | `skills/`, its guidelines included |
| `tests` | `tests/` at the repository root: the kit's scenarios |

Older history also uses areas this list retires: `bin`, for the installer the kit no longer has; `router`, for the kit's own README, since merged into `README.md`; `custom`, `profile`, `rules`, `standards` and `templates`, for files since folded into the kit's README, `skills/` and this file; and before them `project`, `profiles`, `docs` and `collaboration`.

## Risky parts

Nothing in this repository is red: it holds no records, money or access.

| Part | Zone | Why |
|---|---|---|
| `README.md` and `skills/` | Yellow | Changes how every agent behaves |
| `AGENTS.md` and any other agent instruction file at the repository root | Yellow | Points every agent at the README, and holds this repository's facts |
| `LICENSE` | Yellow | Sets what everyone who uses the kit may do |
| `tests/` | Green | Nothing outside this repository runs it |
| `CONTRIBUTING.md` and `LESSONS.md` | Green | Written for people; no agent acts on them |
