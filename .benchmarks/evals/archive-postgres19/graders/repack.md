---
type: regex
target: { source: file, path: answer.sql }
match: contains
flags: im
pattern: 'REPACK\s*\([^)]*CONCURRENTLY'
---
