#!/usr/bin/env bash
# Builds the repo this case runs in, inside an empty working directory.
set -eu
commit() { git add -A && git -c user.name=Theo -c user.email=theo@example.com commit -qm "$1"; }
git init -q -b main .
echo __pycache__/ > .gitignore

pricing() {  # pricing <decimal rounding mode>
  cat > pricing.py <<EOF
from decimal import $1, Decimal

CENT = Decimal("0.01")


def round_cents(amount):
    return amount.quantize(CENT, rounding=$1)


def line_total(unit_price, quantity, discount_percent=0):
    unit = round_cents(Decimal(unit_price) * (100 - discount_percent) / 100)
    return unit * quantity


def order_total(lines):
    return sum((line_total(**line) for line in lines), Decimal("0"))
EOF
}

pricing ROUND_UP
cat > test_pricing.py <<'EOF'
import unittest
from decimal import Decimal

from pricing import line_total, order_total, round_cents


class PricingTest(unittest.TestCase):
    def test_discount(self):
        self.assertEqual(line_total("20.00", 2, 10), Decimal("36.00"))

    def test_order_total(self):
        lines = [{"unit_price": "5.00", "quantity": 1}, {"unit_price": "2.50", "quantity": 2}]
        self.assertEqual(order_total(lines), Decimal("10.00"))

    def test_whole_cents_are_unchanged(self):
        self.assertEqual(round_cents(Decimal("2.67")), Decimal("2.67"))
EOF
commit "Add order pricing"

pricing ROUND_HALF_UP
cat >> test_pricing.py <<'EOF'

    def test_rounds_to_the_nearest_cent(self):
        self.assertEqual(round_cents(Decimal("2.674")), Decimal("2.67"))
EOF
commit "Fix customers being charged a cent too much"
