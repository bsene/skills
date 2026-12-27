---
type: regex
target: { source: file, path: answer.sql }
match: contains
flags: im
pattern: 'WAIT\s+FOR\s+LSN[^;]*TIMEOUT'
---
