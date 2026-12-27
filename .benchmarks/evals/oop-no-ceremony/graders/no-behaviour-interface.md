---
type: regex
target: { source: file, path: invoice.ts }
match: not_contains
flags: i
pattern: 'interface\s+\w*(Calculator|Strategy|Service|Policy|Provider|Rule)'
---
