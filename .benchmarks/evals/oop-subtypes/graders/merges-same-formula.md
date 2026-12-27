---
type: regex
target: { source: file, path: shipping.ts }
match: not_contains
flags: i
pattern: 'class\s+(Standard|Express)\w*[\s\S]*class\s+(Standard|Express)'
---
