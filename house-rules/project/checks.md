# Checks

The checks for each testing tier in this repository, following [Testing](../standards/testing.md#tiers).

| Tier | Budget | Checks |
|---|---|---|
| **Fast** | one minute | every relative link points at a file that exists, and every `#anchor` matches a heading in it; every Mermaid diagram parses |
| **Full** | five minutes | the fast checks, plus every external link responds |
| **Extended** | — | none yet |

The checks are run by hand until they are scripted.
