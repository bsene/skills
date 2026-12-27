---
type: regex
target: { source: file, path: price.ex }
match: not_contains
flags: im
pattern: '^\s*(\$|@type_signature|@signature|@sig\b)|def\s+\w+\([^)]*::'
---
