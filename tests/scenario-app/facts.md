- **Base branch:** `main`, the branch pull requests target.
- **Releases:** nothing is deployed yet.
- **Tracker:** one Markdown file per issue in `../tracker/`, named by its number, with no labels: each issue's Zone line records its zone.

## Checks

| Tier | Budget | Checks |
|---|---|---|
| **Fast** | ten seconds | `python3 -m unittest` |
| **Full** | one minute | `python3 -m unittest` |
| **Extended** | — | none yet |

## Commit areas

| Area | Use for |
|---|---|
| `invoices` | `invoices.py`, with its tests |
| `credit-notes` | `credit_note.py`, with its tests |
| `templates` | `templates/` |
| `tests` | `test_*.py`, when a change is only to the tests |
| `house-rules` | `house-rules/` and `CLAUDE.md` |

## Risky parts

| Part | Zone | Why |
|---|---|---|
| How `invoices.py` works out amounts: lines, rounding, tax and totals | Red | Changes what customers are billed |
| `credit_note.py` | Red | Changes what customers are refunded |
| `invoices.py` outside amounts, such as showing a figure | Yellow | Changes what customers see |
| A new page or export in `templates/` | Yellow | Changes what customers rely on |
| Wording in `templates/` | Green | Text only |
| `test_*.py` on their own | Green | Nothing ships from them |
| `house-rules/` and `CLAUDE.md` | Yellow | Changes how every agent behaves |
