---
type: llm
---

PASS if delivery moves out of the request to a queue or worker AND the event is stored durably with the order change (outbox or same transaction).
FAIL if either part is missing.
