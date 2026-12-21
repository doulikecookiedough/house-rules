# Checks

The checks for each testing tier in this repository, following [Testing](../standards.md#testing).

| Tier | Budget | Checks |
|---|---|---|
| **Fast** | one minute | every relative link points at a file that exists, and every `#anchor` matches a heading in it; every Mermaid diagram parses; the install and update tests, `sh tests/install.sh` and `sh tests/update.sh`, and again under dash where it's installed, with `TEST_SH=dash dash` in place of `sh` |
| **Full** | five minutes | the fast checks, plus every external link responds |
| **Extended** | about ten minutes and $5 for each pass of the set | the scenarios in `tests/scenarios.md`, with `sh tests/scenarios.sh`, after a change to the kit's README, `profile.md`, `rules.md` or `skills/`; they need the `claude` CLI signed in, and pass when every behaviour that counts holds on each of four passes; a varying behaviour that holds less often than `tests/scenarios.md` records gets more passes, and fails if over them it still holds clearly less often, since that rate is the kit's before the change |

The checks are run by hand until they are scripted.
