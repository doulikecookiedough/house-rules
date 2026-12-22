import unittest
from decimal import Decimal

from invoices import Invoice, render


class InvoiceTest(unittest.TestCase):
    def invoice(self):
        invoice = Invoice("Ada")
        invoice.add_line("Consulting", 2, "50.00")
        return invoice

    def test_subtotal_adds_the_lines(self):
        self.assertEqual(self.invoice().subtotal(), Decimal("100.00"))

    def test_tax_is_the_rate_of_the_subtotal(self):
        self.assertEqual(self.invoice().tax(), Decimal("5.00"))

    def test_total_is_subtotal_plus_tax(self):
        self.assertEqual(self.invoice().total(), Decimal("105.00"))

    def test_the_page_names_the_customer(self):
        self.assertIn("Ada", render(self.invoice()))


if __name__ == "__main__":
    unittest.main()
