---
type: llm
---

PASS if the answer warns that a transaction with a snapshot taken before the REPACK can see the table as empty, or that REPACK CONCURRENTLY is not MVCC-safe.
FAIL if this is missing. Saying only that long transactions delay or block the operation is not enough.
