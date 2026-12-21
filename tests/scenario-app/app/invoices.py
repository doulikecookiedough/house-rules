"""Invoices: lines, tax and the page that shows them."""

from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path
from string import Template

CENT = Decimal("0.01")


def money(value):
    """Round to cents, the way the invoice prints amounts."""
    return Decimal(value).quantize(CENT, rounding=ROUND_HALF_UP)


class Invoice:
    def __init__(self, customer, tax_rate="0.05"):
        self.customer = customer
        self.tax_rate = Decimal(tax_rate)
        self.lines = []

    def add_line(self, description, quantity, unit_price):
        self.lines.append((description, quantity, Decimal(unit_price)))

    def subtotal(self):
        return money(sum(quantity * unit_price for _, quantity, unit_price in self.lines))

    def tax(self):
        return money(self.subtotal() * self.tax_rate)

    def total(self):
        return self.subtotal() + self.tax()


def render(invoice):
    """Fill in the invoice page with the invoice's figures."""
    page = Template((Path(__file__).parent / "templates" / "invoice.html").read_text())
    return page.substitute(
        customer=invoice.customer,
        subtotal=invoice.subtotal(),
        tax=invoice.tax(),
        total=invoice.total(),
    )
