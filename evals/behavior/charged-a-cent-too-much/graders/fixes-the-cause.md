---
type: llm
focus: { source: file, path: pricing.py }
---

PASS if a line's total is rounded to cents once, after the discounted price is multiplied by the quantity.
FAIL if the unit price is still rounded before it is multiplied by the quantity, or if the code special-cases particular values.
