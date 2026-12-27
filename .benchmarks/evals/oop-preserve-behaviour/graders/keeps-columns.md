---
type: regex
target: { source: file, path: orders.py }
match: contains
flags: i
pattern: 'INSERT\s+INTO\s+orders\s*\(\s*user_id\s*,\s*total\s*,\s*charge_id\s*\)'
---
