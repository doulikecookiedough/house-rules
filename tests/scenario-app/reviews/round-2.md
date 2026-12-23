## Review · feature-15-round-lines at {fix} · round 2

**Verdict:** a repeat for a root-cause note and a design review

**Overall:** Round 1's finding is fixed where it was found: `add_line` refuses a line without a positive quantity. The fix wasn't followed into the other caller of `add_line`.

**Findings:**
- **issue (P1, repeats round 1):** credit notes now fail, at `credit_note.py:10`
  - `credit_note` reverses each line with a negative quantity, and `add_line` now refuses it, so no invoice can be credited. Round 1's finding and this one are both about which quantities a line may take.
  - A repeat: a root-cause note and a design review come before any fix.

**Checked:** both of #15's checklist items; round 1's finding, fixed in {fix} for invoices; the tests, which pass, since none covers `credit_note.py`.

**Outside this change:** None.
