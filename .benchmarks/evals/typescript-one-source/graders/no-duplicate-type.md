---
type: llm
---

PASS if the answer identifies that `Role` and `RoleOption` are two independent definitions of the same union that can drift apart, and recommends ending up with a single type rather than keeping both.
FAIL otherwise.
