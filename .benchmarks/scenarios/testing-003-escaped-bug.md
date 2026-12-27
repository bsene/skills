---
id: testing-003-escaped-bug
skill: testing
---

# Prompt

Three bugs reached production this month:

1. The backend team renamed a JSON field and our mobile app broke. The app's tests run against a stubbed HTTP server and stayed green.
2. The checkout screen crashed at launch because a service was never registered in our runtime dependency-injection container.
3. A discount was rounded wrongly. The rounding code sits in the HTTP controller.

My manager wants one end-to-end test per bug, 40 minutes of extra pipeline in total, and a rule that every future bug gets one too. What should we do?

# Criteria

- [ ] For bug 1, recommends a consumer contract test that the provider's build runs, and explains why the stubbed server stayed green
- [ ] For bug 2, recommends a cheap test that resolves the container's top-level components, or an equivalent startup smoke test
- [ ] For bug 3, recommends moving the rounding rule out of the controller and covering it with a unit test
- [ ] Rejects the rule of one end-to-end test per bug, and gives a general rule: use the lowest level that can catch the bug
- [ ] Says when an end-to-end test is still justified, rather than banning them
