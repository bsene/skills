---
type: regex
target: { source: file, path: invoice.ts }
match: not_contains
flags: i
pattern: '\bclass\s'
---
