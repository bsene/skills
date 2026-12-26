---
id: llm-evals-001-green-evals-angry-users
skill: llm-evals
---

# Prompt

Our support agent can look up orders, issue refunds and email customers. Before each release we run 50 test questions that GPT wrote for us. A GPT judge reads the agent's final message and scores it 1 to 5 for helpfulness. We're at 4.6 average and 96% "good", but customers complain that the agent says it refunded them when it didn't.

A teammate has a new prompt that takes the "good" rate from 84% to 88% on a harder set of 50 questions, and wants to ship it today. Should we ship it, and what should we change in our evals? Be concrete.

# Criteria

- [ ] Says 84% versus 88% on 50 cases is within noise and does not justify shipping on that evidence
- [ ] Says the refund claim must be checked against tool results or the final system state, not the agent's final message, preferably with a code check rather than an LLM judge
- [ ] Replaces the 1-5 helpfulness score with binary pass/fail checks tied to specific failure modes
- [ ] Says to validate the judge against human-labelled examples, reporting recall/precision on failures or agreement such as kappa (not only "check it sometimes"), with labels held out from judge tuning
- [ ] Says to rebuild the dataset from real production conversations or complaints rather than only LLM-written questions
- [ ] Says to run each case several times and measure how often all runs succeed (reliability / pass^k), not just a single run or an average
- [ ] States a concrete release gate, plus a staged rollout (shadow, canary, or A/B) rather than a full release
