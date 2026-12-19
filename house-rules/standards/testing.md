# Testing

Tests prove that work does what its issue says, and keeps doing it. This standard sets how tests are organised, what makes a test good, and how much testing is enough.

## Tiers

Checks are grouped by when they run, so it is always clear what must pass now.

| Tier | Runs | Holds |
|---|---|---|
| **Fast** | before every commit | unit tests and focused tests of the changed code; linters and formatters |
| **Full** | before a pull request, and in CI | every essential check, including slow ones: database, browser and integration tests, and security scans |
| **Extended** | on demand, on a schedule, or before a release | optional checks that are slow, costly or depend on outside services, such as end-to-end tests against real providers, and performance tests |

- **Every repository defines all three tiers from day one,** even when they run the same command. When a tier grows, splitting it changes a command, not the tests.
- **Slow tests are tagged from the start,** with the test framework's tags or markers, so a split costs nothing when it comes.
- **Each tier has a time budget,** set in `custom/checks.md`. When a tier outgrows its budget, the agent proposes moving its slowest tests to the next tier.
- **A new test goes in the fastest tier it can run in.** Moving a test to a slower tier needs a reason, and never hides a flaky test. A flaky test is fixed or reported, because hiding it weakens a check.

*Known as: the [test pyramid](https://martinfowler.com/bliki/TestPyramid.html), many fast tests and few slow ones, run in the stages of a [deployment pipeline](https://martinfowler.com/bliki/DeploymentPipeline.html).*

## What makes a test good

- **It checks behaviour, not implementation.** It asserts what the code does for whoever calls it, so a refactor that keeps the behaviour keeps the test passing. It uses the real code wherever it can, and fakes only what is slow or outside the test's control, such as the network, the clock and outside services. *Known as: classical testing, as opposed to mockist, from [Mocks Aren't Stubs](https://martinfowler.com/articles/mocksArentStubs.html).*
- **It has been seen to fail.** A test that has never failed may not test anything. A bug fix starts with a test that reproduces the bug.
- **It covers the worst case, not only the typical one:** zero, one, the limit and one past it; the empty state; the largest input; the failure path; and the user who isn't allowed. A check that only covers the typical case passes exactly when it is least needed. *Known as: [boundary-value analysis](https://en.wikipedia.org/wiki/Boundary-value_analysis).*
- **It gives the same result every time,** in any order, alone or in parallel. The clock, randomness and shared data are under the test's control, and each test builds the data it needs.
- **It runs at the lowest level that can catch the problem.** Rules and calculations are tested on their own, the pieces working together in a few integration tests, and only the journeys that matter most end to end.
- **It reads as a specification.** Its name states the behaviour, and its body sets up, acts once, and checks the result.

## How much is enough

Testing effort follows the issue's [risk zone](../rules.md#risk):

| Zone | Tests cover |
|---|---|
| **Every zone** | each item on the issue's checklist that changes behaviour, and for a bug, the test that reproduced it |
| **Yellow and red** | each rule at its boundaries and each way it can refuse; for anything with states, each change it allows and each it must refuse |
| **Red** | also: a step failing halfway, two requests arriving at once, and each role against each action it must be allowed or refused |

- **For red work, check the tests themselves** by breaking the code on purpose. If changing a `>` to `>=` doesn't fail a test, the tests are too weak. *Known as: [mutation testing](https://en.wikipedia.org/wiki/Mutation_testing).*
- **Coverage shows which code ran, not what was checked.** A low number is a warning; a high number is never proof.

*Known as: [risk-based testing](https://en.wikipedia.org/wiki/Risk-based_testing), which spends testing effort where a failure would cost the most.*
