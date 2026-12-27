---
type: regex
target: { source: file, path: orders.py }
match: not_contains
flags: i
pattern: 'f"[^"]*(INSERT|VALUES)'
---
