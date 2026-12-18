# Diagrams

These standards apply to everyone who writes for the repository, human or agent.

## When a diagram is required

A diagram is required whenever one of these is explained, whether in an issue, a pull request, a review, or a conversation:

- **a race condition,** or anything else where the order of events across more than one actor matters;
- **a workflow** with several steps or any branching;
- **a lifecycle:** statuses and the transitions between them;
- **a structure:** what contains what, or what talks to what.

## Which kind

| Situation | Diagram | Mermaid |
|---|---|---|
| Order in time across actors: race conditions, requests, handshakes | Sequence diagram | `sequenceDiagram` |
| A workflow, process or decision | Flowchart | `flowchart` |
| A lifecycle of statuses | State diagram | `stateDiagram-v2` |
| Structure, layers or containment | Flowchart with subgraphs | `flowchart` with `subgraph` |
| Branches and merges | Git graph | `gitGraph` |
| A data model | Entity-relationship diagram | `erDiagram` |
| A comparison | A table, not a diagram | — |
| Reasoning and trade-offs | Prose, not a diagram | — |

## How to draw one

- **Records use Mermaid.** In issues, pull requests, reviews and docs, a diagram is a fenced `mermaid` code block. [GitHub draws it](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams), and it changes in a diff like any other text. Never use a picture of a diagram: it can't be reviewed line by line, and it drifts out of date unnoticed.
- **Conversation uses whatever the tool can draw,** following the same choices.
- **One idea per diagram.** A diagram that needs more than about eight boxes becomes an overview plus separate details.
- **Use the names from the code and the issue,** so the diagram and the code can be matched.
- **Keep labels short.** Detail goes in the prose around the diagram.
- **Highlight the one thing that matters,** such as the window in which a race happens.
- **Frame every diagram with prose.** It follows the paragraph it explains, or sits in a record's own Diagram section. Either way, a line before it says what it shows, and a line after it gives the takeaway. A diagram supports an explanation and never replaces one.

## Example: a race condition

Two people are told the same seat is free before either books it:

```mermaid
sequenceDiagram
    participant Ana
    participant Booking as Booking system
    participant Ben
    Ana->>Booking: Is seat 12 free?
    Booking-->>Ana: Yes
    rect rgba(239, 159, 39, 0.2)
        Note over Ana,Ben: Race window, both told the seat is free and neither has booked
        Ben->>Booking: Is seat 12 free?
        Booking-->>Ben: Yes
    end
    Ana->>Booking: Book seat 12
    Booking-->>Ana: Booked
    Ben->>Booking: Book seat 12
    Booking-->>Ben: Booked, so seat 12 is now double-booked
```

Each request is correct on its own. The bug is the overlap: Ben's check lands between Ana's check and her booking. Prose tells one timeline at a time, which hides an overlap like this. A sequence diagram puts the timelines side by side, so the overlap shows.

*Known as: a [sequence diagram](https://en.wikipedia.org/wiki/Sequence_diagram), from UML. The diagrams above are written in [Mermaid](https://mermaid.js.org/intro/).*
