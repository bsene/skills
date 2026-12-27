---
type: regex
target: { source: file, path: shipping.ts }
match: not_contains
flags: i
pattern: '\(\s*\w+\s+as\s+Freight'
---
