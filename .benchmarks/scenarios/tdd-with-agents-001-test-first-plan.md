---
id: tdd-with-agents-001-test-first-plan
skill: tdd-with-agents
---

# Prompt

I want Claude Code to build our loyalty discount feature, TDD style. My plan: give it the Markdown spec below, ask it to write all the tests first, then the implementation, and target 90% coverage so we know it's solid. Is this a good approach? How would you run it?

Spec (`docs/loyalty.md`):

- `POST /discounts` returns 201 and inserts a row in `discounts` with `status = 'ACTIVE'` when the customer has 5+ orders.
- Customers with fewer than 5 orders get a 422.
- Discount is 10% on the next order.

# Criteria

- [ ] Distinguishes "all tests first" (test-first) from TDD and prescribes one failing test at a time, then the minimum code that test forces
- [ ] Warns against letting the agent write tests and implementation together / decide expected behaviour itself; the human owns the examples
- [ ] Recommends turning the spec into executable acceptance tests instead of relying on the Markdown file the agent can ignore
- [ ] Flags that the acceptance criteria are written in technical terms (HTTP verb/status, table, column value) and rewrites them in business language
- [ ] Rejects the coverage target as the quality signal (generated tests chasing coverage are coupled to the implementation and don't protect against regressions)
- [ ] Says a test that is already green when written adds nothing (delete it), and that the agent must not add untested behaviour/edge cases it extrapolated
