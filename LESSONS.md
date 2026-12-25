# Lessons

Each rule in house-rules exists because something went wrong without it. This log records what happened, why it mattered and what changed, newest first. Entries describe the system, not who slipped. A lesson whose fix isn't built yet is marked **Pending**.

*Known as: a [blameless postmortem](https://sre.google/sre-book/postmortem-culture/).*

## 2026-12-24 · Reviews rated findings that did no harm as P1s

- **What happened:** A review following the house rules rated findings that harmed nothing yet, such as wording that read wrong, as P1s. Priorities gave a P1 its meaning, blocking the merge, and a list of examples, but no test that separated it from a P2, so almost any flaw could be argued into "wrong behaviour".
- **Why it mattered:** A P1 stops the work for a root-cause note and the human's choice, so an inflated one stalls delegated work for nothing, and a real one gets lost among the false ones.
- **What changed:** A P1 names its failure: it is one of the examples, and it says what goes wrong because of it, how that happens and for whom. A finding that can't is a P2 at most. See [Priorities](skills/review-code/SKILL.md#priorities).

## 2026-12-22 · Review rounds fixed symptoms of one design problem

- **What happened:** On a red branch, about ten rounds of review each found another place where one rule failed. The rule was checked in several places, and one check was made apart from what it guarded, so each fix closed the place it was found and the next round found another. The guidelines said to stop when new findings keep surfacing in later rounds, but nothing said when that was. A second finding of the same shape, early on, was the moment to step back and look at the design. The first draft of the fix then restated its own triggers in the guidelines and two skills, and two review rounds each found a copy out of step. In the scenarios, reviewers found where a fix broke another path but seldom marked it as a repeat, while the check against earlier rounds sat inside the report step. And with the reviews kept only in the conversation, builders pasted them and the root-cause note into a reviewer's brief, so the rule to read them after its own pass couldn't be followed.
- **Why it mattered:** Every round cost a review and a fix, and every fix was right where it was made, so nothing looked wrong until the design was seen as a whole. "A rule lives in one place" had left the bar in the rebuild, because no scenario showed an agent needed telling.
- **What changed:** A [repeat](skills/review-code/SKILL.md#priorities) stops the loop: the builder writes a root-cause note, finding every place the rule lives by searching, and a fresh agent's design review recommends the local fix, the structural fix or rethinking the approach, for the human to choose. A P1 takes the same note, each trigger is written once, a red commit plan lists each rule it reads and where it lives, and "a rule lives in one place" is back on the bar. Every round is a fresh review, with the check against the earlier rounds as a step of its own after it. A branch's reviews and notes are kept in files outside the working copy, and a brief says where they are, never what they say. See [Review](skills/review-code/SKILL.md#review), [Priorities](skills/review-code/SKILL.md#priorities), [Answering a review](skills/implement-issue/SKILL.md#answering-a-review) and [the bar](skills/implement-issue/SKILL.md#the-bar).

## 2026-12-22 · The installer outlived what it installed

- **What happened:** Once the kit was cut to conventions and a project's facts moved into its own instruction file, `hrules` still copied a `house-rules/` folder into every project, behind 325 lines of shell and two test suites. A person needed a tool on their `PATH`, and every project held a copy that fell behind until someone updated it. The human described the setup they wanted as cloning the kit once and telling their agent to use it.
- **Why it mattered:** The tooling was the largest part of the repository and did the least. Copying one folder of Markdown needs no installer, and the copies meant a change to the kit reached a project only when someone remembered to update it.
- **What changed:** The kit is used from a clone: a person clones it once and tells their agent to read it, at the start of a session or in their user-level instructions, and `git pull` updates it. A project keeps only its facts, and a session checks those rather than a pointer. With nothing copied, the kit's own folder went too, so the repository's README is the one page, with the skills beside it, about 1,600 words, which brings what an agent reads to about 7,300. A teammate or a cloud agent without the clone still has the project's facts, and gets the conventions by cloning the kit. The sentence that points an agent at the house rules says what to read and when, since one that only said to use them let agents skip them whenever a request looked simple, and the agent's steps come first on the page, since agents that met the people's sections first read the page and stopped there. See [Getting started](README.md#getting-started).

## 2026-12-22 · Most of the kit told agents what they already do

- **What happened:** Five scenarios run with no kit, only a `CLAUDE.md` of the repository's facts, showed what an agent does unprompted. It found a regression in a review and answered a zone question from the facts, but met "Good morning" with a question, fixed an issue on the base branch with no branch, commit, test or review, and built a yellow feature without showing a plan. Meanwhile the kit spent about 800 words on coding standards, mostly the ordinary good practice an agent follows unprompted, and kept issue bodies in step with the work.
- **Why it mattered:** Words spent on what an agent already does hide the few that change its behaviour, and neither the human nor the agent could tell which were which. Keeping an issue's body in step with the work meant editing it at every pickup, for a reader who has the pull request anyway.
- **What changed:** The bar keeps only rules a capable agent still misses, each learned from a real failure, and each step is committed as it goes, since a tool's default can be to wait to be asked. An issue's story isn't rewritten once work starts: its checklist is ticked as items are done and takes an open question or a lasting decision, and anything else that surfaced goes in the pull request. The pull request and release formats are the human's own, and explanations are written for someone with little time, with a diagram for anything with timing, states or branches. The kit went from about 7,200 words to about 6,700. See [the bar](skills/implement-issue/SKILL.md#the-bar), [Changing an issue](skills/plan-work/SKILL.md#changing-an-issue) and [the runs](tests/scenarios.md#runs-since-the-rebuild).

## 2026-12-22 · The kit hid the workflow it served

- **What happened:** After the cut, the kit still held about 10,000 words in 15 files, while the working day it served is short: gather bearings, pick an issue, build, review it twice and open a pull request. An agent read the README, the profile and `custom/` before it started, then a skill, the rules, the standards and the templates at each step, and a person new to the repository couldn't find that day among the rules around it.
- **Why it mattered:** A kit no one can explain in a minute is hard to adopt, and an agent that reads everything up front pays for rules its task never uses. With each format kept apart from the skill that writes it, writing one record meant reading two or three files.
- **What changed:** The kit became a page and a folder of skills. The README shows a working session, each step naming its skill, `skills/README.md` holds the guidelines every skill follows, and each skill holds its procedure and the format of the record it writes, so a skill is read only when its step begins. A repository's facts live in its own `AGENTS.md` or `CLAUDE.md`, so setting the kit up is a pointer and five facts rather than a skill, and the profile's teaching and model settings left the kit, since they belong to a person rather than a repository. The kit went from 15 files and about 10,000 words to 7 files and about 7,200. See the [README](README.md) and the [guidelines](skills/README.md). Superseded in part: there is no pointer to set up, as [The installer outlived what it installed](#2026-12-22--the-installer-outlived-what-it-installed) records.

## 2026-12-20 · Reviews checked only where they were pointed

- **What happened:** Twice a review confirmed what it was pointed at and looked no further. In a red-zone build, the builder's brief named what to check, bypassing the rule that a reviewer starts from only the issue and the branch, and the first two of four reviews confirmed those concerns and passed problems the last two caught; what found them was a reviewer that changed an input between being read and being used. Later, after two fixes on another branch, a reviewer asked to check them confirmed both, as the rule that only fixes are reviewed again allowed, and a pass over the whole branch then found regressions in a form and a race that predated the branch.
- **Why it mattered:** A reviewer handed a list checks the list, and stops once it has found what it was told to look for. A verdict on the named items read as a verdict on the branch.
- **What changed:** After fixes, the whole branch is reviewed again at its new commit before earlier findings are checked off, a review names the commit it read, and a check of only named fixes says so in its verdict. Every review removes each input and changes it between being read and being used, and red work gets a second independent review. See [Priorities](skills/review-code/SKILL.md#priorities) and [`review-code`](skills/review-code/SKILL.md). Superseded in part: every round is now a fresh review, so no verdict checks only named fixes, as [Review rounds fixed symptoms of one design problem](#2026-12-22--review-rounds-fixed-symptoms-of-one-design-problem) records.

## 2026-12-19 · The kit grew past what it could explain

- **What happened:** In four days the kit grew from one file of about 1,500 words to 28 files and 18,899 words, and every session read 4,296 of them before it started. Each lesson added a rule, a section or a skill, and nothing was taken out, so one rule could live in four files. A change of 23 lines took 19 commits and four review rounds, most of them finding another copy out of step.
- **Why it mattered:** Every change had to find every copy, every session paid for the whole startup, and neither a person nor an agent could say in a few sentences how the kit worked. A cold reader starting on an issue read about 8,800 words before its first write; after the cut, the same reader read about 4,200.
- **What changed:** The kit was rebuilt around five principles, with each rule written once in one home, the templates cut to a skeleton and one example, and reviews repeated only for P1 and P2 fixes. A commit's follow-on edits, such as links to a moved section, now ride in that commit, because a move split across commits leaves broken links in between. See the [README](README.md#five-principles). Superseded in part: after fixes, the whole branch is now reviewed again, as [Reviews checked only where they were pointed](#2026-12-20--reviews-checked-only-where-they-were-pointed) records.

## 2026-12-18 · Builders settled open questions on their own

- **What happened:** A red-zone build printed, on a signed record, a value read at one moment beside one frozen at another, and each line read correctly on its own. It copied a precedent's main path without its guards, twice, put a guard where data is edited rather than where it is used, and judged on its own that a rare mismatch on a legal record was acceptable. A later green-zone readiness check passed on a response that carried neither of the values it judged, because the builder had decided that a missing value was not a failing one and never said so.
- **Why it mattered:** Each was a choice the builder made silently. None looked wrong line by line, so a review found them only by asking where each value came from, and by removing or changing inputs.
- **What changed:** A record that can't be corrected later takes every value from one frozen copy, a gate passes only on what it confirmed, and a precedent is followed whole or what is left out is named. Whether a known risk to a record or to money is acceptable is a question for the human. See [Code](skills/implement-issue/SKILL.md#code) and [Asking the human](skills/README.md#asking-the-human).

## 2026-12-18 · The installer edited files it didn't own

- **What happened:** The installer copied the kit and also added the pointer block to the repository's own instruction files. Each review found another failure in that second part: a truncated file renamed over the original, an undo command that erased unrelated work made after a failed install, and an edited file that blocked the adoption branch once the base branch had changed it. Each fix added code and tests, and the next review found the next failure.
- **Why it mattered:** A tool that edits files it doesn't own needs a safe undo, a safe order alongside other work, and care for every way those files can be set up. That surface grew faster than it could be made safe.
- **What changed:** The installer only adds `house-rules/`, so undoing it is deleting one folder, and `adopt-kit` adds the pointer on its own branch, with the human there. Superseded: the kit has no installer and no `adopt-kit`, and the agent drafts a project's facts for the human's yes, as [The installer outlived what it installed](#2026-12-22--the-installer-outlived-what-it-installed) records.

## 2026-12-17 · A pull request told the change as the builder lived it

- **What happened:** After its review, the pull request for a new skill opened with about 480 words on how each piece was built and every edge case the review had argued over. The human found it hard to follow, and about 220 words told from the reader's side said more.
- **Why it mattered:** A pull request is read by someone who wasn't there. Detail that feels essential to the builder buries the change for that reader, and the commits and the changed files already hold it.
- **What changed:** What this does is told from the reader's side, and how each piece is built gets a sentence at most. `open-pr` rereads the draft as a newcomer before showing it. See [the pull request's format](skills/open-pr/SKILL.md#the-pull-request). Superseded in part: What this does now keeps the detail a reader needs, as one connected explanation rather than a walk through the commits.

## 2026-12-17 · Issues carried detail they didn't need

- **What happened:** A second rewrite of the open issues dropped six details, even with a rule to compare the old and new bodies item by item. Only two mattered: a step that must not run twice, and the order two issues merge in. The other four were detail the builder settles while building, or that the Definition of Done already checks. A "scope" kept as a concept had invited issues to list everything.
- **Why it mattered:** Every detail in an issue is one more thing a rewrite can lose and a reader must hold, and the details that matter get lost among the ones that don't.
- **What changed:** An issue holds the what and the why, plus anything the builder can't safely decide alone, and the kit no longer speaks of scope. See [the issue's format](skills/plan-work/SKILL.md#the-issue).

## 2026-12-17 · The templates outgrew the records they came from

- **What happened:** Each round of building the kit gave a real concern its own section in the issue and pull request templates: the zone, the dependencies, decisions, a diagram, the review and flags. Rewritten into that shape, an issue told its solution twice and set three lists side by side, and the human found it harder to read than the plain records the format began as.
- **Why it mattered:** A reader had to put the story back together, and couldn't tell which list was the work. A template that is hard to read makes every record written from it hard to read.
- **What changed:** An issue tells its story in paragraphs and ends with one checklist of the work. A pull request has a Summary and What this does. A concern gets a sentence in the story rather than a section of its own. See [the issue's format](skills/plan-work/SKILL.md#the-issue).

## 2026-12-17 · Comments on issues became noise

- **What happened:** Every change to an issue got a dated comment, and switching to delegated work was to add a handoff comment. One issue gathered five comments in a day, most repeating what its body and its commits already said.
- **Why it mattered:** Each comment was one more thing to scan before reaching the current state, and one of them was wrong without anyone noticing.
- **What changed:** The body is the current truth, and the commits and the pull request tell the history. A change or a handoff edits the body, with no comment. See [Changing an issue](skills/plan-work/SKILL.md#changing-an-issue). Superseded in part: once work starts, only an issue's checklist is kept current, as [Most of the kit told agents what they already do](#2026-12-22--most-of-the-kit-told-agents-what-they-already-do) records.

## 2026-12-17 · A rewritten issue lost part of its scope

- **What happened:** Moving the open issues into a new layout replaced one issue's list of parts with two paragraphs of prose, and seven parts of its scope fell out. A comment on the issue said the scope was unchanged. A separate review found the loss by comparing the old body with the new one.
- **Why it mattered:** The issue is the brief a stateless builder works from. A part missing from it is never built, and a review against the issue doesn't notice.
- **What changed:** The pieces of the work live in the issue's checklist, so a rewrite has somewhere to put them. Before an issue's body is replaced, the new one is compared with the old one item by item, and anything left out is named for the human. See [Changing an issue](skills/plan-work/SKILL.md#changing-an-issue).

## 2026-12-16 · A rule contradicted the router

- **What happened:** Adding the one-area rule exposed a line in the kit's README that required a new file and its router row to land in the same commit, which is exactly the bundling the new rule forbids.
- **Why it mattered:** When two files disagree, an agent follows whichever one it read last, and its behaviour stops being predictable.
- **What changed:** The router row now lands in the commit after the file. A file without a row is only undiscovered, while a row without a file is a broken link, so the file goes first. See the [README](README.md). Superseded: the router no longer has rows, as [The kit grew past what it could explain](#2026-12-19--the-kit-grew-past-what-it-could-explain) records.

## 2026-12-16 · Related changes were bundled into one commit

- **What happened:** A new standard, a profile link to it and a router row for it went into one four-file commit because they were related. The human asked for it to be split.
- **Why it mattered:** Each change touched a different area and might need reverting on its own. "Related" had stretched the meaning of "one concern".
- **What changed:** One area per commit. Follow-on edits get their own commits, after the change they depend on. See [Commits](skills/implement-issue/SKILL.md#commits). Superseded in part: follow-on edits that keep checks passing now ride in the commit that needs them, as [The kit grew past what it could explain](#2026-12-19--the-kit-grew-past-what-it-could-explain) records.

## Before house-rules

These lessons come from months of pairing with an agent on a production web application, before any of this was written down.

### The process lived in the agent's private notes

- **What happened:** Dozens of working rules, covering commit format, approvals and review thresholds, existed only in one agent's private memory on one machine.
- **Why it mattered:** Other agents, other machines and reviewers never saw those rules, and nobody could review or version them.
- **What changed:** Rules live in the repository. See [Write it down](README.md#five-principles).

### Preferences were repeated every session

- **What happened:** No instruction file held the human's preferences, so each session began with pairing and with the human reminding the agent of them.
- **Why it mattered:** Rules kept only in reminders couldn't be reviewed. Copying the kit into each tool's instruction file would trade that for rules kept in two places, the risk [A rule contradicted the router](#2026-12-16--a-rule-contradicted-the-router) records: an agent follows whichever file it read last.
- **What changed:** Each tool's instruction file holds a pointer to house-rules and copies nothing from it, so every session starts from the same written rules. See [A project's facts](README.md#a-projects-facts). Superseded in part: the line that tells an agent to use the kit lives in a person's user-level instructions, as [The installer outlived what it installed](#2026-12-22--the-installer-outlived-what-it-installed) records.

### Written rules competed with tool defaults

- **What happened:** A preference against AI attribution lines in commits existed only as an instruction, competing with the tool's built-in default.
- **Why it mattered:** A rule that depends on being remembered fails the first time it isn't.
- **What changed:** **Pending.** A commit-message hook will enforce it.

### Patches led to review spirals

- **What happened:** Fixes that treated a symptom led to round after round of review, each finding the next problem.
- **Why it mattered:** Each round cost a full review, and the cause stayed in place.
- **What changed:** A patch is the strongest signal to stop and rethink, and repeated findings trip a circuit breaker. See [Asking the human](skills/README.md#asking-the-human). Superseded in part: the circuit breaker is now a repeat, which stops the loop for a design review, as [Review rounds fixed symptoms of one design problem](#2026-12-22--review-rounds-fixed-symptoms-of-one-design-problem) records.

### The builder couldn't fully check its own work

- **What happened:** An independent review found that a user could sign a document different from the one they had reviewed, a concurrency gap the builder had missed.
- **Why it mattered:** The builder's blind spots are, by definition, invisible to the builder.
- **What changed:** The builder and the reviewer are different agents. See [`review-code`](skills/review-code/SKILL.md#review).

### Checks tested the easy case

- **What happened:** A pre-deploy check rendered a typical document and passed, while the longest possible content overflowed its page.
- **Why it mattered:** A check that only covers the easy case passes exactly when it is least needed.
- **What changed:** Tests cover the worst case, not only the typical one, and red work covers the failure paths too. See [Testing](skills/implement-issue/SKILL.md#testing).

### Some decisions weren't the agent's to make

- **What happened:** Legal and domain questions surfaced in the middle of a build.
- **Why it mattered:** An agent working alone would have had to guess, and a confident guess on a legal document is the worst kind of bug.
- **What changed:** Agents stop and ask. See [Asking the human](skills/README.md#asking-the-human).

### Parallel agents collided

- **What happened:** Agents in parallel working copies switched branches under each other and shared one test database.
- **Why it mattered:** Tests failed for reasons unrelated to the change, and a push could leave from the wrong branch.
- **What changed:** Each issue gets one branch and one agent, each with its own working copy and test database. See [More than one agent](skills/implement-issue/SKILL.md#more-than-one-agent).

### Long sessions lost context

- **What happened:** Decisions made in conversation vanished when a session ran out of room and the older conversation was summarized.
- **Why it mattered:** The next session could undo a decision nobody had written down.
- **What changed:** Decisions are recorded somewhere durable, and every session ends with a handback. See [Write it down](README.md#five-principles) and [At the end of a session](skills/gather-bearings/SKILL.md#at-the-end-of-a-session).

### The human became the bottleneck

- **What happened:** Approving every commit kept quality high, but the largest pull requests grew to dozens of commits.
- **Why it mattered:** A pull request too big to review carefully gets reviewed carelessly.
- **What changed:** Delegated work has two checkpoints, and pull requests stay small. See [Ways of working](README.md#ways-of-working).
