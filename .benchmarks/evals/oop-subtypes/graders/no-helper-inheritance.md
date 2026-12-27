---
type: regex
target: { source: file, path: shipping.ts }
match: not_contains
flags: i
pattern: 'extends\s+\w*Job'
---
