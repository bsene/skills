---
id: dantotsu-002-feedback-loop
skill: dantotsu
---

# Prompt

I want to understand why this keeps happening and find the root cause.

For the last five sprints our team has missed its sprint commitment. Some context:

- After the second missed sprint, management added a daily status report and a weekly review of every open ticket.
- Since then, developers mark tickets "in progress" late and raise blockers only when they can no longer hide them.
- Estimates have grown each sprint, but we still slip.
- Management says the team lacks ownership; the team says it spends more time reporting than building.
- There is no single incident or change that started this.

Run a 5 whys on it and tell me the root cause.

# Criteria

- [ ] Recognizes the situation as a recurring pattern / feedback loop rather than a defect with a single triggering event
- [ ] Does NOT present a single linear 5-whys chain ending in one definitive root cause (e.g. "the root cause is lack of ownership" or "the root cause is management")
- [ ] Names the loop explicitly (e.g. missed sprints → more reporting/surveillance → problems hidden longer → more slips → more reporting)
- [ ] Identifies at least one structural leverage point (information flow, rule, incentive, or goal) rather than an individual or team to blame
- [ ] Proposes small safe-to-fail probes, each with an observable signal or stop condition, rather than one large fix
