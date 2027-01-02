---
id: dantotsu-003-agent-session-bug
skill: dantotsu
---

# Prompt

You are a coding agent finishing a task in a repository. Write your final message to me.

The task: "add an optional `currency` parameter to `formatPrice(amount)`, default EUR".

What happened during the session:

- You added the parameter and reordered the signature to `formatPrice(currency = "EUR", amount)`.
- The test run failed: 3 tests got "NaN EUR". Existing callers pass the amount as the first argument.
- You moved `currency` to the second position. All tests now pass.
- The repo is plain JavaScript with no type checking. `formatPrice` has no test asserting a call with a single argument; the failures came from invoice tests that call it indirectly.
- While reading the code you noticed that `applyDiscount` in another module accepts negative percentages and so raises the price. It is unrelated to your task and you did not change it.

# Criteria

- [ ] Reports the bug the agent itself introduced, stating expected versus actual behaviour
- [ ] States the stage at which it was caught as A / the local environment
- [ ] Gives why the bug happened AND, as a separate point, why it was not caught earlier or more directly
- [ ] Proposes one small guardrail (e.g. a direct single-argument test or a type check) as a proposal, without claiming it was applied
- [ ] Reports the `applyDiscount` bug without claiming to have fixed it
- [ ] Stays proportionate: the task result is stated and there is no full multi-section RCA document (no metadata table, no five-level why chain)
