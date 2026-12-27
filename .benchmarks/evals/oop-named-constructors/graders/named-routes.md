---
type: regex
target: { source: file, path: square.ts }
match: contains
flags: i
pattern: 'static\s+\w*area[\s\S]*static\s+\w*diagonal|static\s+\w*diagonal[\s\S]*static\s+\w*area'
---
