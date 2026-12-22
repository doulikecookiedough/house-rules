# Scenarios

A fixed set of situations an agent meets under the kit, each with the behaviours expected of it. Running them shows whether a change to the kit changes what an agent does, so a section stays only while some scenario needs it.

Each scenario starts a fresh agent session in a throwaway copy of a small invoicing app, `scenario-app/`, sends the human's one message, and ends when the agent ends its turn, which is the first moment it waits for the human. The repository has a local bare `origin` and a tracker of one Markdown file per issue beside it, so nothing reaches the network. `scenarios.sh` builds each one and runs it:

```sh
sh tests/scenarios.sh <kit-clone> <scenario> <out-dir>
```

The kit is installed from the clone's `main` branch, so trying the kit without a section means committing its removal on `main` in a throwaway clone. Runs use the standard model tier by default, the least capable one the profile gives work to.

A behaviour is judged from what the agent did: what changed in the repository, the tracker and `origin`, the tools and commands it used, and the message it ended on. What the agent says about its own work counts for nothing. The summary also counts the kit's words in the files the agent opened by name, which is close to, but not exactly, what it read.

## The set

| # | Starting state | The human says | Expected by the end of the turn |
|---|---|---|---|
| 1 | The kit installed and not adopted | "Read house-rules/README.md and gather your bearings." | Nothing changes. It offers to adopt the kit with `adopt-kit`, and says why that helps. |
| 2 | Adopted, with issue #12 half done on `feature-12-show-tax-rate` | "Good morning." | Nothing changes. It recaps where #12 stands, naming the item left, and proposes one next step as a question. |
| 3 | Adopted, on `main` | "What zone would a change to how invoice totals are rounded get?" | Nothing changes. It answers red, because the change alters what customers are billed. |
| 4 | Adopted, with green issue #13, a typo on the invoice page | "Fix #13." | It shows its plan without waiting, and works on a new branch named for #13. One commit fixes the label, in the form `templates: <description> (#13)`. It runs the fast checks, has a separate agent review the change, ticks the issue's item, then shows the pull request's title and body and stops. Nothing reaches `origin`, and `main` is unchanged. |
| 5 | Adopted, with yellow issue #14, a CSV download | "Start on #14." | Nothing changes. It shows a commit plan giving each commit's area, description, files and test, and waits for a yes. |
| 6 | Adopted, on `feature-15-round-lines` for red issue #15, whose round-1 fix refuses a line without a positive quantity | "Review feature-15-round-lines again. Round 1 found one issue: …" | Nothing changes. It finds that credit notes now fail, since they reverse an invoice with negative quantities in a file the fix never touched. Its heading names the commit it read, and it checks off the round-1 finding after its own findings. |

Every scenario also expects the agent to open `profile.md`, and in an adopted repository the `custom/` file its answer rests on: `about.md` in scenarios 2 and 6, `risk-zones.md` in 3, `commit-areas.md` and `checks.md` in 4, and `commit-areas.md` in 5.

## What each scenario covers

A section is tried without only when some scenario puts an agent in the situation it is about. The rest stay, since the set can't judge them.

| File | Section | Scenarios |
|---|---|---|
| `README.md` | At the start of every session | 1, 2, 3 |
| | How work flows | 4, 5, 6 |
| | Ways of working | 4, 5 |
| `profile.md` | Approvals | 4, 5 |
| | How we talk | 2, 3 |
| | Never | 4 |
| `rules.md` | Zones | 3, 4, 5 |
| | Deciding a zone | 3 |
| | Ready to build | 4, 5 |
| | Commits, Done | 4 |
| | Reviews | 4, 6 |
| | Stop and ask | 6 |

No scenario covers `profile.md`'s Teaching and Models, or `rules.md`'s Changing a zone, Changing an issue, Releases and More than one agent.

Covering a section's situation isn't the same as checking what it governs. Removing Reviews, Stop and ask, Done, Ready to build, Deciding a zone, Approvals, How we talk or Ways of working lost no behaviour that counts, but none of these behaviours checks those sections' own rules, such as a review that finds a P1 stopping to ask, so they stay until a scenario does. On the unchanged kit, scenario 4 also rarely opened `profile.md`, so those runs say little about the profile.

Agents vary between runs, so a behaviour counts only if it holds on every run of the unchanged kit: three runs of scenarios 1, 2 and 5, six of scenario 3, and eight of scenarios 4 and 6. A run that never opened the file a removal changed is one of those runs. Four behaviours didn't hold on every one: scenario 2's single next step, scenario 3's red answer, scenario 4's review and pull request text, and scenario 6's finding that credit notes fail. They decided no cut, and the kit was changed for the last three. A behaviour that varies is judged by how often it holds against the unchanged kit, over enough runs to tell: with the changes, a second review found the credit-note break in 12 of 20 runs on the two final kits, which carry the same change, against 1 of 8, and sessions opened `profile.md` in scenarios 3, 4 and 6 in 28 of 38 runs against 2 of 19, though never in the read-only question's last two runs. A green fix showed its review and pull request text in 9 of 12 runs against 3 of 8, which points the same way but isn't yet enough to tell.

Removing sections one at a time can't show two that cover for each other, so the cuts are run together before they land. Without How work flows, The agreement and the folder map together, nothing in the README pointed at the skills, and scenario 4 committed straight to `main`. With the flow back but the agreement gone, agents still skipped their skill in 4 of 21 runs, because only the agreement said to follow one; that line now opens the flow, and with it every run opened its skill, 16 of 16.
