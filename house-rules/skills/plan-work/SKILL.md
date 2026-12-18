---
name: plan-work
description: Shape what to build and why before any issue exists (a description of what exists and what changes, what done means, and slices with risk zones and the decisions needed), then present it as a plan for the human to approve. Use when the human describes new work or asks to plan a feature, fix or change.
---

# Plan work

**Starts from:** the human's description of new work, or an existing issue picked to be built, often after [`triage-issues`](../triage-issues/SKILL.md).
**Hands to:** [`write-issue`](../write-issue/SKILL.md), once the human approves the plan.

This skill produces a plan, not code and not issues. The plan stays a proposal until the human approves it, and then `write-issue` records it.

## 1. Understand

- **Restate the goal** in one sentence, and why it matters: the problem, and who it is for.
- **Read what exists:** the relevant code, any planning documents and related issues, so the plan neither duplicates nor contradicts them.
- **When the plan starts from an existing issue,** read it with its comments and triage note, and keep what its author observed, such as the steps to reproduce a bug.
- **If the request is unclear,** ask before shaping anything, in the shape set out in [How to ask](../../collaboration.md#how-to-ask).

## 2. Shape

- **Description.** What exists and why it needs to change, then what changes, with a list of its parts or steps if it has several. Follow the [issue template](../../templates/issue.md#template) for its length and for what is left out.
- **Done when.** Write observable outcomes that someone can check, not activities.
- **Slices.** Each slice ships on its own as one issue and one pull request. Order the slices and note what each depends on. Small work is a plan with one slice.

*Known as: the [INVEST](https://en.wikipedia.org/wiki/INVEST_(mnemonic)) checklist. Each slice is Independent, Negotiable, Valuable, Estimable, Small and Testable.*

## 3. Check

- **A zone for each slice,** with its reason, following [Risk](../../rules/risk.md). The riskiest part decides. Look for a split that lowers a red slice.
- **The decisions needed from the human,** each with a recommendation. Product, domain, legal, money and security questions are never guessed.
- **A diagram** when the work involves a flow, a lifecycle, a race or a structure, following [Diagrams](../../standards/diagrams.md).

## 4. Present

- **Present the plan** in the conversation, in the shape of the [plan template](../../templates/plan.md).
- **Wait for the human's approval.** Changes go into the plan itself, not into side notes.
- **Once the plan is approved,** hand it to `write-issue`.
