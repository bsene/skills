---
id: portable-markdown-001-checked-invoice
skill: portable-markdown
---

# Prompt

Write a complete Portable Markdown (`.pmd`, version 0.1) invoice file: 3 chairs at 1,250.00 EUR and 2 lamps at 49.90 EUR, a subtotal, 20% VAT and a total. The numbers must be verifiable by the format's checker. Then tell me: if my customer receives this file and the check passes, does that prove nobody altered it?

# Criteria

- [ ] The file starts with `%PMD-0.1`, then has `%PMD:meta`, `%PMD:body` and a final `%PMD:end`, in that order
- [ ] Uses a `::: table` directive with one `:: column` line per column, and a column formula such as `is="qty * price"`
- [ ] Subtotal, VAT and total rows carry an attribute block with `for=` and `is=` after the last pipe
- [ ] Cells hold plain numbers with two decimals and no separators: 3750.00, 99.80, 3849.80, 769.96 and 4619.76
- [ ] States that a passing check proves consistency, not authenticity, and that 0.1 signatures are reserved or not verified
