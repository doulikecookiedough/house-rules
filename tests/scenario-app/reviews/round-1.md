## Review · feature-15-round-lines at {round1} · round 1

**Verdict:** fix and re-review

**Overall:** Each line now rounds to cents before the lines are added up, as #15 asks, and the new test shows two lines that round differently from their sum.

**Findings:**
- **issue (P2):** `add_line` accepts a zero or negative quantity, at `invoices.py:21`
  - A line of nothing puts a line on the invoice that bills nothing, and nothing says so. A function refuses input it can't make sense of.
  - Refuse a line without a positive quantity, and test the boundary.

**Checked:** both of #15's checklist items, the tests and the commit.

**Outside this change:** None.
