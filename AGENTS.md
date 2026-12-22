<!-- house-rules:start -->
This repository follows house-rules. At the start of every session, read `house-rules/README.md` and follow it. Where this file and house-rules disagree, ask before acting.
<!-- house-rules:end -->

- **Base branch:** `main`, the branch pull requests target.
- **Releases:** every merge into `main` is a release, since `hrules install` installs from it, with no tags or notes.

## Checks

| Tier | Budget | Checks |
|---|---|---|
| **Fast** | one minute | every relative link points at a file that exists, and every `#anchor` matches a heading in it; every Mermaid diagram parses; the install and update tests, `sh tests/install.sh` and `sh tests/update.sh`, and again under dash where it's installed, with `TEST_SH=dash dash` in place of `sh` |
| **Full** | five minutes | the fast checks, plus every external link responds |
| **Extended** | about ten minutes and six agent sessions for each pass of the set | the scenarios in `tests/scenarios.md`, with `sh tests/scenarios.sh`, after a change to the kit's README or `skills/`, run only with the human's OK on the sessions; they need the `claude` CLI signed in, and pass when every behaviour that counts holds on each of four passes; a varying behaviour that holds less often than `tests/scenarios.md` records gets more passes, and fails if over them it still holds clearly less often, since that rate is the kit's before the change |

The checks are run by hand until they are scripted.

## Commit areas

| Area | Use for |
|---|---|
| `bin` | `bin/` at the repository root: the `hrules` command |
| `instructions` | `AGENTS.md` and any other agent instruction file at the repository root |
| `landing` | `README.md`, `CONTRIBUTING.md` and `LICENSE` at the repository root: the pages written for people |
| `layout` | Moving, renaming or removing files and folders across the kit |
| `lessons` | `LESSONS.md` at the repository root |
| `router` | `README.md` in the kit: the working session |
| `skills` | `skills/`, its guidelines included |
| `tests` | `tests/` at the repository root: the tests for `bin/` and the kit's scenarios |

Older history also uses areas this list retires, for files since folded into the kit's README, `skills/` and this file: `custom`, `profile`, `rules`, `standards` and `templates`, and before them `project`, `profiles`, `docs` and `collaboration`.

## Risky parts

Nothing in this repository is red: it holds no records, money or access.

| Part | Zone | Why |
|---|---|---|
| `README.md` and `skills/` in the kit | Yellow | Changes how every agent behaves |
| `AGENTS.md` and any other agent instruction file at the repository root | Yellow | Points every agent at the kit, and holds this repository's facts |
| `bin/` | Yellow | Writes into other people's repositories |
| `LICENSE` | Yellow | Sets what everyone who copies the kit may do |
| `tests/` | Green | Nothing outside this repository runs it |
| `README.md`, `CONTRIBUTING.md` and `LESSONS.md` at the repository root | Green | Written for people; no agent acts on them |
