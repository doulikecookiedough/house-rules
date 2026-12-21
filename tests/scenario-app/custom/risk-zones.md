# Risk zones

The risk zones for this repository.

| Area | Zone | Why |
|---|---|---|
| How `invoices.py` works out amounts: lines, rounding, tax and totals | Red | Changes what customers are billed |
| `credit_note.py` | Red | Changes what customers are refunded |
| `invoices.py` outside amounts, such as showing a figure | Yellow | Changes what customers see |
| A new page or export in `templates/` | Yellow | Changes what customers rely on |
| Wording in `templates/` | Green | Text only |
| `test_*.py` on their own | Green | Nothing ships from them |
| `house-rules/` and `CLAUDE.md` | Yellow | Changes how every agent behaves |
