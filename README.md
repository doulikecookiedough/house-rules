# House rules

House-rules is a small kit of Markdown rules, skills and templates that sets out how coding agents work in your repository. Every piece of work gets a risk zone that decides how much you approve, work moves from a plan to an issue, a build, a second agent's review and a pull request, and you always merge. The kit lives in a `house-rules/` folder in your repository and works with any agent that reads an instruction file, such as `AGENTS.md` or `CLAUDE.md`. Its own [README](house-rules/README.md) is written for agents; this page is for you.

## Getting started

### What you need

- git, and a POSIX shell: macOS, Linux, or WSL or Git Bash on Windows
- the GitHub CLI, `gh`, signed in, for the steps that read and write issues and pull requests
- an agent that reads an instruction file at the top of your repository

### Install

Clone the kit once, and put its `bin/` folder on your `PATH`:

```sh
git clone https://github.com/doulikecookiedough/house-rules.git ~/house-rules
echo 'export PATH="$HOME/house-rules/bin:$PATH"' >> ~/.zshrc
```

Use `~/.bashrc` if your shell is bash, and open a new terminal. Put the folder on `PATH` rather than linking the script elsewhere, because `hrules` finds the kit next to itself and refuses to run through a link.

Then, at the top of the repository you want the kit in, with nothing uncommitted:

```sh
hrules install
```

### What you'll see

```
Installed house-rules <version> into <your repository>/house-rules.
Nothing outside house-rules/ changed, and nothing is committed. To undo the install, delete that folder.
Next: start an agent session here and say: Read house-rules/README.md and gather your bearings.
The agent will offer to adopt the kit, which adds the pointer and commits it all on its own branch.
```

`hrules` checks everything before it writes anything, and a refusal says why in one line. It refuses a subfolder of a repository, uncommitted changes, ignore rules that would hide the kit's files, a repository that already has a `house-rules/` folder, and a kit clone that isn't on `main`, so work that hasn't merged never reaches your repository.

### Adopt

Start a session with your agent in the repository and say:

> Read house-rules/README.md and gather your bearings.

The agent finds the kit isn't adopted yet and offers to adopt it. Adopting is always done together with you, on a branch of its own. The agent surveys your repository without changing it, then drafts its own commit areas, risk zones and checks one file at a time for your yes, adds a pointer to the kit at the top of your instruction files, and creates the `zone: green`, `zone: yellow` and `zone: red` labels. The branch goes through review and a pull request like any other change, and once you merge it, every new session starts from the kit.

### Update

Bring the kit's clone up to date, then run `hrules update` at the top of your repository:

```sh
git -C ~/house-rules pull
hrules update
```

It replaces the kit's files, leaves your `custom/` folder alone, lists the kit's commits since your version, and commits nothing. Review the diff with your agent, then commit it.

### Remove

Delete the `house-rules/` folder, and the block between `<!-- house-rules:start -->` and `<!-- house-rules:end -->` in your instruction files. The zone labels can stay or go.
