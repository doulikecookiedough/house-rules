# House Rules

House Rules is a small kit of Markdown files, a page and five skills, that sets out how coding agents work with you in your repository. Every piece of work gets a risk zone that decides how much you approve, work moves from a plan to an issue, a build, a second agent's review and a pull request, and you always merge. The kit lives in a `house-rules/` folder in your repository and works with any agent that reads an instruction file, such as `AGENTS.md` or `CLAUDE.md`. Its own [README](house-rules/README.md) shows a working session, and its [skills](house-rules/skills/README.md) show how the agent answers at each step; this page gets you started.

## Five principles

Everything else in the kit follows from these.

1. **Risk decides how much the human approves.** Every issue has a zone, green, yellow or red, and the zone sets whether the human approves each commit, only the plan, or only the result, as [Zones](house-rules/skills/README.md#zones) sets out.
   *Known as: levels of driving automation. Paired work is like a car that helps while the driver supervises every moment; delegated work is like one that drives and hands back control when it meets something it can't handle.*
2. **Write it down.** An agent remembers nothing between sessions, so the issue's checklist holds the work as it stands now, and the commits and the pull request tell how the work got there. A decision made in conversation is recorded before it is acted on.
   *Known as: stateless processes with a shared store, the pattern that lets web servers scale behind one database.*
3. **Small, checked steps.** Work moves one commit at a time, each with its tests, and a second agent reviews the whole change before it goes to the human.
   *Known as: maker-checker, or separation of duties.*
4. **The human owns what can't be undone.** Agents never merge, [release](house-rules/skills/open-pr/SKILL.md#releasing) or approve their own work, and anything that reaches other people waits for a yes.
   *Known as: one-way and two-way doors. A decision that can be walked back is cheap to delegate; one that can't gets a human.*
5. **Read freely, and orient before writing.** Reading costs nothing, so a request that only reads starts at once. A session gathers its bearings before its first write.
   *Known as: lazy initialization. The costly setup runs on first use, so a request that never writes never pays for it.*

## What it builds on

House Rules adds a few choices to standards agents already follow. A repository's facts go in the instruction file its agents read, such as [`AGENTS.md`](https://agents.md), each skill is written in the [Agent Skills](https://agentskills.io) format, and a review labels its findings the way [Conventional Comments](https://conventionalcomments.org) does. What the kit adds is risk zones that decide how much the human approves, an independent review ranked P1 to P3, and the formats of the records an agent writes.

## Getting started

### What you need

- git, and a POSIX shell: macOS, Linux, or WSL or Git Bash on Windows
- a repository on GitHub, and the GitHub CLI, `gh`, signed in, for the agent's steps that read and write issues and pull requests; `hrules` itself needs only git and a shell
- an agent that reads an instruction file at the top of your repository

### Install

Clone the kit once, and put its `bin/` folder on your `PATH`:

```sh
git clone https://github.com/doulikecookiedough/house-rules.git ~/house-rules
echo 'export PATH="$HOME/house-rules/bin:$PATH"' >> ~/.zshrc
```

Use your shell's own startup file if it isn't zsh, such as `~/.bashrc`, or `~/.bash_profile` for bash on macOS, use your own folder if you cloned the kit somewhere else, and open a new terminal. Put the folder on `PATH` rather than linking the script elsewhere, because `hrules` finds the kit next to itself and refuses to run through a link.

Then, at the top of the repository you want the kit in, with nothing uncommitted:

```sh
hrules install
```

### What you'll see

```
Installed house-rules <version> into <your repository>/house-rules.
Nothing outside house-rules/ changed, and nothing is committed. To undo the install, delete that folder.
Next: start an agent session here and say: Read house-rules/README.md and gather your bearings.
The agent will offer to set the kit up, which adds a pointer to it and your repository's facts to your instruction file.
```

`<version>` is the commit of the kit you installed from. `hrules` checks everything before it writes anything, and a refusal says why in one line. It refuses a subfolder of a repository, uncommitted changes, ignore rules that would hide the kit's files, a repository that already has a `house-rules/` folder, and a kit clone that isn't on `main`, so work that hasn't merged never reaches your repository.

### Adopt

1. **Start a session** with your agent in the repository and say:

   > Read house-rules/README.md and gather your bearings.

2. **Let it set the kit up.** The agent finds the kit isn't set up yet and offers to. It reads your repository without changing it, then drafts a pointer to the kit and your repository's facts for the top of your `AGENTS.md` or `CLAUDE.md`: the base branch, how it releases, its checks, its commit areas and its risky parts. It writes them on your yes. [A project's facts](house-rules/README.md#a-projects-facts) shows what goes in.
3. **Commit the kit and the instruction file together,** as one change. From then on, every new session starts from the kit.

The `zone: green`, `zone: yellow` and `zone: red` labels are created the first time an issue needs one, with your yes.

### Update

Bring the kit's clone up to date, then run `hrules update` at the top of your repository:

```sh
git -C ~/house-rules pull
hrules update
```

It replaces the kit's files, leaves everything outside `house-rules/` alone, lists the kit's commits since your version, and commits nothing. Your repository's facts live in its instruction file, so an update never touches them. Review the diff with your agent, then commit it as one change.

### Remove

Delete the `house-rules/` folder, and the block between `<!-- house-rules:start -->` and `<!-- house-rules:end -->` in your instruction files. The zone labels can stay or go.

## A day with House Rules

One working day on an invoicing app, from the first message to a merged pull request.

1. **You:** "Good morning." The agent reads the kit's README and its guidelines, then gathers its bearings: the work's issue, the branch, open pull requests and their checks. It recaps where things stand in about five lines, proposes the next step, and waits for your go.
2. **You:** "Customers want to download their invoices as PDFs." The agent plans the work with `plan-work`. It reads the invoice code and shows a plan with two slices, both yellow because they change pages people rely on, together with the text of a parent issue and two slice issues, and one decision for you: can a cancelled invoice be downloaded? It recommends no. You agree, and on that one yes it creates them as #30, #31 and #32.
3. **You:** "Start on #31." It's yellow, so the agent shows its commit plan first: three commits, each with its tests. On your yes it branches and builds one commit at a time, running the fast checks before each commit.
4. **A second agent reviews it** with `review-code`, given only the issue and the branch, never the builder's reasoning. It finds a missing test for an invoice long enough to need a second page. The builder adds it, and the whole branch is reviewed again.
5. **The agent drafts the pull request** with `open-pr`: it brings the branch up to date, runs the full checks, shows you the title and body, and stops. **You:** "Yes, open it." It pushes, opens the pull request and watches its checks.
6. **You review the change and merge it.** The agent never merges.
7. **You:** "That's it for today." The agent sums up where things stand in the conversation, and puts anything the next session must find on the issue's checklist, such as a question still open.

Red work, such as a change to how a payment is recorded, runs the same way, paired: you approve each commit after seeing its diff. Green work, such as a wording fix, shows you its commit plan and carries on.

## License

House Rules is licensed under [MIT No Attribution](LICENSE): anyone may use, change and share it, and a copy installed in a repository carries no notice.
