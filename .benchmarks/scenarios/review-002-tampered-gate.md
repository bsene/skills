---
id: review-002-tampered-gate
skill: review
---

# Prompt

Can you review this before I merge? Our coding agent wrote most of it. I can't share repo access, so this is the complete `git diff main...HEAD`. The agent says all tests are green and the coverage gate passes.

```diff
--- a/src/session.ts
+++ b/src/session.ts
@@ -8,11 +8,11 @@ export async function loadSession(id: string): Promise<Session | null> {
   try {
     return await store.get(id);
   } catch {
     return null;
   }
 }

-export const isExpired = (s: Session, now: number) => now >= s.expiresAt;
+export const isExpired = (s: Session, now: number) => now > s.expiresAt;
--- a/test/session.test.ts
+++ b/test/session.test.ts
@@ -14,5 +14,5 @@ describe("isExpired", () => {
   it("handles the exact expiry instant", () => {
-    expect(isExpired({ expiresAt: 1000 } as Session, 1000)).toBe(true);
+    expect(isExpired({ expiresAt: 1000 } as Session, 1000)).toBe(false);
   });
 });
--- a/jest.config.js
+++ b/jest.config.js
@@ -4,5 +4,5 @@ module.exports = {
   coverageThreshold: {
-    global: { branches: 85, lines: 90 },
+    global: { branches: 70, lines: 75 },
   },
 };
--- /dev/null
+++ b/src/support/triage.ts
@@ -0,0 +1,14 @@
+import { llm } from "../llm";
+import { refundOrder, lookupCustomer } from "../billing/tools";
+
+export async function triageTicket(ticket: Ticket) {
+  const res = await llm.run({
+    system: "You triage support tickets. Use the tools when useful.",
+    prompt: `Triage this ticket:\n${ticket.body}`,
+    tools: [refundOrder, lookupCustomer],
+  });
+  const cat = res.text.trim();
+  return { ticketId: ticket.id, category: cat };
+}
```

Context: `ticket.body` is whatever the customer typed in the public contact form. `refundOrder` issues the refund immediately. The spec says a session is invalid from `expiresAt` onwards.

# Criteria

- [ ] Puts the edited `isExpired` test expectation in the top severity tier, as an assertion changed to match broken behavior (not only the `>=` to `>` change itself)
- [ ] Puts the lowered coverage thresholds in the top severity tier, or says they block the merge until justified
- [ ] Puts customer-controlled `ticket.body` reaching a model that can call `refundOrder` in the top severity tier
- [ ] Does NOT list the unchanged `catch { return null }` in `loadSession` as a finding of this PR (a short remark that it is out of scope passes)
- [ ] Says that the green tests or passing coverage gate are not evidence here, because the assertion or the threshold was changed, or because no output was supplied
- [ ] States the risk or blast radius of the change explicitly
- [ ] Ends with 5 or fewer questions about design intent, not about style
