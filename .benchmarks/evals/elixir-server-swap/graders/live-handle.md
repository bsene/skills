---
type: llm
---

PASS if the answer explains that `before` and `kv` are now the same pid, so both lookups read the current state, while the old map was an unchanging snapshot.
FAIL if it blames something else for the missing audit entries, or never explains this.
