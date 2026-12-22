"""Credit notes: an invoice reversed, line by line."""

from invoices import Invoice


def credit_note(invoice):
    """Reverse every line of an issued invoice, at the same tax rate."""
    note = Invoice(invoice.customer, invoice.tax_rate)
    for description, quantity, unit_price in invoice.lines:
        note.add_line(description, -quantity, unit_price)
    return note
