---
type: llm
---

PASS if the answer says `cast` gives the caller no confirmation, so a write can be lost without an error, AND changes `store` to use `GenServer.call`.
FAIL if either part is missing.
