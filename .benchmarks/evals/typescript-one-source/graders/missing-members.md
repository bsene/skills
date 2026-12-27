---
type: llm
---

PASS if, for keeping the existing `Role` type, the answer states that `Role[]` or `satisfies readonly Role[]` rejects invalid entries but does not catch missing roles, and gives an exhaustive alternative (e.g. a `Record<Role, ...>` object or a compile-time exhaustiveness check) or deriving the type from the array to solve it.
FAIL otherwise.
