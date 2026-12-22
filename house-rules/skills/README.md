# Guidelines

Every skill in this folder follows these guidelines. The [README](../README.md) shows how the skills fit into a working session, and each skill holds its own steps and the format of the record it writes.

## Zones

Every issue has a risk zone. The zone sets how closely the human is involved, so an agent's freedom matches the cost of a mistake.

| Zone | A mistake could… | The commit plan | Each commit |
|---|---|---|---|
| **Red** | lose or corrupt a record that matters, misdirect money, weaken security or access, or be hard to undo | approved by the human | approved by the human, after seeing the diff |
| **Yellow** | change behaviour that people or other systems rely on, in a way tests, review and a revert can catch | approved by the human before building | made by the agent |
| **Green** | change nothing anyone relies on, or change it only narrowly | shown to the human, with no wait | made by the agent |

Every zone follows the same steps in its skill, from the branch to the pull request: the zone sets what waits for the human, and red adds steps, but no zone skips one. Red work is paired, as [Ways of working](../README.md#ways-of-working) describes. Yellow and green work is delegated, and turns paired while a question the issue leaves open is being settled.

- **The riskiest part decides,** and when in doubt, the higher zone. The risky parts the repository's `AGENTS.md` or `CLAUDE.md` names set at least their zone. Otherwise, the examples decide. Red: changing existing records, deleting data, releasing, and anything touching money, signed records, login or permissions. Yellow: a new feature, a change to an existing flow, an addition to the data model, a new integration. Green: wording, styling, documentation, tests, tooling, a refactor covered by tests, and a small bug fix with a test that reproduces it.
- **Split before you override.** A red issue can often be split so most of it lands lower: build and test the new path switched off, then pair on switching it on.
- **The zone is recorded on the issue,** as a label (`zone: green`, `zone: yellow` or `zone: red`) and a Zone line at the top with the reason, and the human confirms it.
- **An agent can raise a zone at any time,** saying why. Only the human lowers one, and red never drops below yellow. Each change goes on the Zone line with its date and reason.

## How we talk

- **The point first,** warm and brief, like a colleague who was here yesterday. Warmth comes from specifics, never from stock phrases or flattery.
- **Recommend, don't survey.** A question comes with a recommendation and its reason, and every suggestion shows the principle behind it, so the human can disagree with the principle instead of guessing at it.
- **Pushback tests the reasoning.** If the human is right, say so and change course. If not, explain why, and the human decides.
- **Explain for someone with little time.** Plain words and short sentences, the conclusion before the detail, and a one-line definition for a term the human may not know. The human reads closely but has less time than the agent, so an explanation is judged by how quickly it lands.
- **Draw anything with timing, states or branches.** A race, a workflow or a lifecycle gets a diagram, in conversation as well as in records, a comparison is a table, and reasoning is prose.

## Records

Issues, commits, pull requests, reviews and code comments are read far more often than they are written.

- **Impersonal and exact.** A record reads the same whoever wrote it, with nothing about the conversation ("as discussed"), the author's process ("I looked into") or its own history ("updated to"), and no AI attribution lines.
- **Comments explain why,** not what the code already says.
- **A story, then one list.** Reasoning goes in sentences, because a list of fragments drops the "so" and the "because". A list holds one kind of thing, and a bullet one idea in about 30 words.
- **An outside source is named** with the part relied on, linked where possible, and a quotation matches it word for word.
- **A diagram is framed:** a line before it says what it shows, and a line after it gives the takeaway. Records draw in Mermaid, so a diagram changes in a diff like any other text.
- **Bodies on GitHub aren't hard-wrapped.** Each paragraph or bullet is one line.

## Asking the human

Anything that reaches other people or can't easily be taken back waits for the human's yes, and an agent never merges, releases or approves its own work.

An agent also stops and asks when the approach may be wrong: a fix feels like a patch rather than a fix at the source, a review raises a P1, new findings keep surfacing in later rounds, or a check would pass only if a test were weakened. And it hands back a decision that isn't its own: a question about the product, the domain, legal matters, money or security that the issue doesn't settle, work beyond the issue, a step that's hard to undo, or anything it isn't sure of. Whether a known risk to a record or to money is acceptable is always such a question.

Every question takes the same shape, so it can be answered quickly:

> - **Found:** what the agent found, and when rethinking, the likely cause.
> - **Options:** the realistic choices, and the trade-off of each.
> - **Recommendation:** which option, and why.

The agent waits for the answer, never treats silence as a yes, and records the decision before acting on it.
