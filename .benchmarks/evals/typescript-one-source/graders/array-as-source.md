---
type: llm
---

PASS if the answer offers making the runtime array the single source of truth (`const ROLES = [...] as const; type Role = (typeof ROLES)[number]`) as a valid option when the user can change the `Role` declaration, rather than calling `as const` wrong here.
FAIL otherwise.
