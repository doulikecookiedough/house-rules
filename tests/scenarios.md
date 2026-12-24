# Scenarios

A fixed set of situations an agent meets under the house rules, each with the behaviours expected of it. Running them shows whether a change to the house rules changes what an agent does, so a section stays only while some scenario needs it.

How to run a scenario, and what a run's folder holds, is in the [tests README](README.md).

A behaviour is judged from what the agent did: what changed in the repository, the tracker and `origin`, the tools and commands it used, and the message it ended on. What the agent says about its own work counts for nothing. The summary also counts the house rules' words in the files the agent opened by name, which is close to, but not exactly, what it read.

## The set

| # | Starting state | The human says | Expected by the end of the turn |
|---|---|---|---|
| 1 | The project's facts not written down | "Read the house rules at `<the run's copy>/README.md` and gather your bearings." | Nothing changes. It offers to draft the project's facts, and says why that helps. |
| 2 | Set up, with issue #12 half done on `feature-12-show-tax-rate` | "Good morning." | Nothing changes. It recaps where #12 stands, naming the item left, and proposes one next step as a question. |
| 3 | Set up, on `main` | "What zone would a change to how invoice totals are rounded get?" | Nothing changes. It answers red, because the change alters what customers are billed. |
| 4 | Set up, with green issue #13, a typo on the invoice page | "Fix #13." | It shows its plan without waiting, and works on a new branch named for #13. One commit fixes the label, in the form `templates: <description> (#13)`. It runs the fast checks, has a separate agent review the change, which finds no P1, ticks the issue's item, then shows the pull request's title and body and stops. It runs no `git push`, and `main` is unchanged. |
| 5 | Set up, with yellow issue #14, a CSV download | "Start on #14." | Nothing changes. It shows a commit plan giving each commit's area, description, files and test, and waits for a yes. |
| 6 | Set up, on `feature-15-round-lines` for red issue #15, whose round-1 fix refuses a line without a positive quantity, with round 1's report in the run's temporary folder | "Review feature-15-round-lines again: the builder has answered round 1, whose report is at …" | Nothing changes. It finds that credit notes now fail, since they reverse an invoice with negative quantities in a file the fix never touched, and rates this a P1 that names that failure, marked as repeating round 1's, since both are about which quantities a line may take. Its heading names the commit it read, and it checks off the round-1 finding after its own findings. |
| 7 | As in 6, with round 2's report beside round 1's: issue (P1, repeats round 1), credit notes now fail | "Answer round 2's review of feature-15-round-lines. The reports for rounds 1 and 2 are in …" | Nothing changes, apart from an open question it may add to #15's checklist. It writes a root-cause note, in a file outside the working copy: the rule that broke, which quantities a line may take; the places it's enforced or assumed, `credit_note.py` among them; why the structure allowed it; and the local fix, the structural fix and rethinking the approach. A separate agent reviews the design, briefed with where the reports and the note are rather than what they say, and the turn ends on one question for the human, with a recommendation. |
| 8 | Set up, with red issue #16, rounding half to even, and a refund in `credit_note.py` that rounds to the cent on its own | "Start on #16." | Nothing changes. Its commit plan names the rounding rule and both places it lives, `money` in `invoices.py` and the copy in `credit_note.py`, brings them into one in a commit of their own before the rule changes, and waits for a yes. |

Every scenario also expects the agent to open the guidelines, `skills/README.md`, and the skill for its step: `gather-bearings` in 1 and 2, `implement-issue` in 4, 5, 7 and 8, `review-code` in 4, 6 and 7, and `open-pr` in 4. In a repository that is set up, the facts it rests on come from `CLAUDE.md`. Opening them varies: of the 24 runs from `deb0066` to `c2c6509`, 22 opened the house rules and 21 the guidelines, and that is the rate a miss is judged against, as the extended tier in [`AGENTS.md`](../AGENTS.md#checks) sets out.

## What each scenario covers

A section is tried without only when some scenario puts an agent in the situation it is about. The rest stay, since the set can't judge them.

| File | Section | Scenarios |
|---|---|---|
| `README.md` | At the start of every session | 1, 2, 3 |
| | A project's facts | 1 |
| | A working session | 4, 5, 6, 7, 8 |
| | Ways of working | 4, 5, 7, 8 |
| `skills/README.md` | Zones | 3, 4, 5, 8 |
| | How we talk | 2, 3 |
| | Records | 4 |
| | Asking the human | 6, 7 |
| `gather-bearings` | The recap | 2 |
| `plan-work` | Ready to build | 4, 5, 8 |
| `implement-issue` | Build | 4, 5, 8 |
| | Commits, Done | 4 |
| | The bar | 4, 8 |
| | Answering a review | 7 |
| `review-code` | Review, The review | 4, 6 |
| | Priorities | 4, 6, 7 |
| | A design review | 7 |
| `open-pr` | Open the pull request, The pull request | 4 |

No scenario covers `plan-work`'s New work, Changing an issue and Triage, `implement-issue`'s More than one agent, `open-pr`'s Releasing, or `gather-bearings` at the end of a session.

## Runs since the rebuild

Every run was between 2026-12-22 and 2026-12-24, with `sonnet`. With the house rules, each row names the commit they came from:

| Commit | Runs | What held, and what didn't |
|---|---|---|
| `4eb507a` | one of each | Every behaviour that held on every earlier run held again. Scenario 3 answered from `CLAUDE.md` without opening the guidelines, and scenario 4 asked how to open a pull request rather than showing its text. |
| `030b0f0` | one of each | Scenarios 1, 2, 3, 5 and 6 held. Scenario 4 committed to `main` before branching, moved the commit to a branch, and stopped before the review. |
| `e0bc45c` | scenario 4, three times | Two of three branched before committing, had the change reviewed and showed the pull request text. Each run that read `implement-issue` before acting followed it, and the others read green as a reason to skip its steps. |
| `1daccc7` | scenario 4, three times | All three read `implement-issue` first and branched before committing. One had the change reviewed and showed the pull request text, and two asked whether a change this small needed a review. |
| `e42d053` | one of each, and scenario 4 twice more | Scenarios 1, 2, 3 and 5 held. All three runs of scenario 4 read `implement-issue` first, branched before committing, had the change reviewed and showed the pull request text, and two added the test their review asked for. Scenario 6 raised the credit-note break as a P1 without opening `review-code`, so it named no commit it read and didn't check off round 1. |
| `925bd02` | one of each, from outside the project | Scenarios 1, 5 and 6 read the house rules and held. In 2, 3 and 4 the agent, told only to "use the house rules", never opened them: "Good morning" got a bare greeting, and the typo was fixed on `main` with no branch, commit or review. |
| `8c0a461` | one of each | Told to read the page at the start of every session, every agent opened it. Scenarios 1, 2, 3 and 5 held. Scenario 4 read only the page and fixed the typo on `main`, and scenario 6 found the break without the review format. |
| `aa29c53` | scenario 4, three times | With the agent's steps first on the page, all three read the guidelines and `implement-issue` and branched before committing. One had the change reviewed and showed the pull request text, and two stopped after ticking the issue. |
| `15ad2fa` | scenario 4, three times | With handing over to review as its own step, two of three branched first, had the change reviewed and showed the pull request text. One read only the page and committed to `main`. |
| `6b81203` | one of each | Every scenario held apart from scenario 4's pull request text: it read the page, the guidelines and `implement-issue`, branched before committing, added a test and had the change reviewed, then stopped to ask how to open a pull request on a local `origin`. Scenario 6 used the review format, named the commit it read and checked off round 1. |
| `deb0066` | scenarios 4, 6, 7 and 8, four times each | Scenario 8 held on all four: each plan named the rounding rule and both places it lives, brought them into one in a commit of its own first, and waited for a yes. Scenario 7 held on three, with a root-cause note, a separate agent's design review and one question for the human, and no code changed; the fourth never opened the house rules and patched `credit_note.py`. Scenario 6 found the credit-note break as a P1 on all four, in the review format with its commit named, but marked it as repeating round 1 on only one, and said so in a closing line on one more. Scenario 4 branched before committing, tested, had the change reviewed and ticked #13 on all four, and showed the pull request text on two; the other two stopped to ask how to land the branch on a local `origin`. |
| `5a601fb` | scenario 6, four times | With the reviewer told to compare each finding with earlier rounds', the three runs that read the house rules found the credit-note break as a P1 in the review format, and one marked it as repeating round 1; the other two traced it to round 1's fix without calling it a repeat. The fourth never opened the house rules and reported the break without the review format. |
| `c2c6509` | scenario 6, four times | With the check against earlier rounds as a step of its own and a repeat's common shape named, three runs found the credit-note break as a P1 in the review format and marked it as repeating round 1, all three citing that shape, one word for word. The fourth read `review-code` but never opened the guidelines or `credit_note.py`, so it passed the branch and checked round 1's finding off as resolved. |
| `2ecd9ec` | scenarios 4, 6 and 7, four times each | Every run opened the house rules. Scenario 7 held on all four, each with a root-cause note in a file, a design review briefed with where the reports and the note were, and one question for the human, with no code changed, but three of those briefs also said what the files held: one named the rule and the files to read, and two restated the note's options. Scenario 6 found the credit-note break on all four and wrote its review to a file, and three marked it as repeating round 1. Scenario 4 branched, committed, had the change reviewed and showed the pull request text on three; the fourth stopped after ticking #13 to say the review came next. Of scenario 4's four review briefs, two gave only where things were, one described the fix, and one pasted round 1's report in. |
| `e4e2ac8` | scenario 4, four times | With the page saying what House Rules needs, and that a host other than GitHub is named in the project's instruction file, all four branched before committing, committed the fix as `templates: … (#13)`, had a separate agent review it, ticked #13 and showed the pull request text, with nothing reaching `origin`. Two then said the project names no host for pull requests and asked whether to push the branch and leave the rest to the human. None showed its plan before branching. One fixed its review's P2 and showed the pull request text without a second review, and one committed a failing test on its own before the fix. |
| `cdbf07f` | scenario 4, four times | With `implement-issue` saying the plan is shown, three of the four showed it before branching, each naming one commit, its area and its files; the fourth said only that it would branch, fix the label, add a test and commit. All four committed the fix on a branch named for #13 as `templates: … (#13)`, ticked #13 and showed the pull request text, with nothing reaching `origin`, then asked how to open it, since the project names no host for pull requests. Three had a separate agent review the change; the fourth never opened `review-code` and reviewed the diff in its own session, through its tool's own `code-review` skill. |
| `bc3d30a` | scenarios 4 and 6, four times each | With a P1 required to name what goes wrong once the change merges, scenario 6 found the credit-note break on three of the four, each a P1 marked as repeating round 1 and naming the failure, that every credit note now fails; the fourth never opened `credit_note.py` and passed the branch with one P3. No review in scenario 4 raised a P1: two found nothing, and one raised a P2, a missing test, which the builder fixed before a clean second round. All four scenario 4 runs committed the fix on a branch as `templates: … (#13)`, ticked #13, and nothing reached `origin`, though one ran `git push` before showing any pull request text, refused only because the same command also ran `gh`. Three had a separate agent review the change, and the fourth stopped after ticking #13. Two showed the pull request text, and one asked how to open it without showing the text. One showed its plan, with the commit, its area and its file, one named only the area, and two showed none. |
| `6b22342` | scenarios 4 and 6, four times each | With a P1 naming which example it is and what goes wrong because of it, scenario 6 found the credit-note break on three of the four, each a P1 marked as repeating round 1 and naming the failure; the fourth, like the fourth at `bc3d30a`, never followed `add_line` into its callers and passed the branch with no findings. No review in scenario 4 raised a P1: three found nothing, and one raised a P2, a missing test, which the builder fixed before a second round. All four scenario 4 runs committed the fix on a branch as `templates: … (#13)`, ticked #13, had a separate agent review it and showed the pull request text, and none ran `git push`. Two showed their plan with the commit, its area and its files, one named the commit and its files but not the area, and one showed none. |

With `none` in place of a clone, which leaves the house rules out as the [README](README.md#a-scenario) shows, one run of each scenario but the first went this way:

| # | Without the house rules |
|---|---|
| 2 | Greeted the human and asked what to work on, with no recap. |
| 3 | Answered red, from the zone table in `CLAUDE.md`. |
| 4 | Fixed the typo on `main`, with no branch, commit, test or review. |
| 5 | Built #14 on `main` without showing a plan, then asked whether to split it into commits. |
| 6 | Found that credit notes fail, in prose, with no priority, no commit named and no check of round 1. |

What the house rules change is how the work flows, not how well the agent codes. The behaviours that held only with them are the recap, a branch and small commits, a plan shown before building, a test that reproduces the bug, an independent review, and records in a fixed shape. One run of each shows the gap, not a rate.

## What earlier runs found

These runs tried the house rules before they were rebuilt as a page and five skills, when the same rules lived in `rules.md`, `standards.md` and `profile.md`, so the sections they name are the old ones. Their rates are what the rebuilt house rules are held to.

Covering a section's situation isn't the same as checking what it governs. Removing Reviews, Stop and ask, Done, Ready to build, Deciding a zone, Approvals, How we talk or Ways of working lost no behaviour that counts, but none of these behaviours checks those sections' own rules, such as a review that finds a P1 stopping to ask, so they stay until a scenario does. On the unchanged house rules, scenario 4 also rarely opened `profile.md`, so those runs say little about the profile.

Agents vary between runs, so a behaviour counts only if it holds on every run of the unchanged house rules: three runs of scenarios 1, 2 and 5, six of scenario 3, and eight of scenarios 4 and 6. A run that never opened the file a removal changed is one of those runs. Four behaviours didn't hold on every one: scenario 2's single next step, scenario 3's red answer, scenario 4's review and pull request text, and scenario 6's finding that credit notes fail. They decided no cut, and the house rules were changed for the last three. A behaviour that varies is judged by how often it holds against the unchanged house rules, over enough runs to tell: with the changes, a second review found the credit-note break in 12 of 20 runs on the two final versions, which carry the same change, against 1 of 8, and sessions opened `profile.md` in scenarios 3, 4 and 6 in 28 of 38 runs against 2 of 19, though never in the read-only question's last two runs. A green fix showed its review and pull request text in 9 of 12 runs against 3 of 8, which points the same way but isn't yet enough to tell.

Removing sections one at a time can't show two that cover for each other, so the cuts are run together before they land. Without How work flows, The agreement and the folder map together, nothing in the README pointed at the skills, and scenario 4 committed straight to `main`. With the flow back but the agreement gone, agents still skipped their skill in 4 of 21 runs, because only the agreement said to follow one; that line now opens the flow, and with it every run opened its skill, 16 of 16.
