---
name: testing
description: >
  Design or review testing strategy, test portfolios, and test quality. Use for
  unit/integration/contract/E2E choices, flaky or brittle tests, mocks and test
  doubles, BDD review, legacy-code testing, production QA, and testing LLM or
  AI-generated systems. Also covers TCRDD / TCR (test && commit || revert,
  red-green-refactor, baby steps, commit on green, revert on failure, approval-gated
  TDD) and HTTP API smoke tests (smoke test, critical path test, CI gate, Hurl,
  .hurl files, curl smoke test). Also coaching a team in TDD (Samman method, learning
  hours, ensemble working, code katas).
---

# Testing — Strategy & Philosophy

**Coding agents will write or backfill tests, or you must decide whether to trust theirs?** Always read [Testing With AI Coding Agents](references/ai-agent-testing.md) before answering: file selection, automatic rejection rules, attempt limits, trust model.

Testing is not verification after the fact. It is feedback on design. A test that is hard to write reveals coupling in production code. A test that is hard to name reveals unclear thinking about behavior. The test suite is the living specification of the system — what the code is actually supposed to do. That's true whether a human or an AI agent wrote the code.

---

## Core Beliefs

| Belief                                    | What it means in practice                                                                                                         | Anti-pattern it prevents                                                                                          |
| ----------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| Hard to test = design problem             | Refactor the design, not the test                                                                                                 | Mocking everything to force testability                                                                           |
| Tests are specification, not verification | Name tests as sentences describing behavior                                                                                       | Tests named after implementation details                                                                          |
| Mocks are a smell, not a strategy         | Prefer real collaborators or fakes                                                                                                | Mock-heavy suites that survive bugs                                                                               |
| Pure functions are the testability ideal  | Push I/O to the edges; keep business logic pure                                                                                   | Business logic tangled with side effects                                                                          |
| Green must mean releasable                | A failing build is a stop-the-line signal, not noise                                                                              | Retrying flaky tests until the suite happens to pass                                                              |
| Test behavior, not design principles      | SRP and other architectural rules guide _how_ code is structured; assert _what_ the code does, not whether it obeys a design rule | Tests that count methods, check class responsibilities, or assert SOLID compliance instead of observable outcomes |

---

## The Test Portfolio

The test pyramid describes a useful default distribution, not a law. Unit tests form the base because they are fast and precise. Higher-level tests are valuable because they exercise wiring, collaboration, and user journeys. The portfolio rule is: choose the cheapest layer that gives the scenario the confidence it needs.

| Layer           | Count   | Speed           | Purpose                                              | Fragility                      |
| --------------- | ------- | --------------- | ---------------------------------------------------- | ------------------------------ |
| **Unit**        | Many    | ms              | Pure behavior specification                          | Low if behavior-focused        |
| **Component**   | Some    | ms–seconds      | One deployable service through its public interface  | Low–medium                     |
| **Integration** | Some    | seconds         | Real collaborators in one process/system             | Medium                         |
| **Contract**    | Some    | ms–seconds      | Consumer/provider expectations at a service boundary | Low if contract-focused        |
| **E2E / UI**    | Few     | seconds–minutes | First-of-its-kind user journey                       | High — minimize                |
| **Production**  | Ongoing | near-real-time  | Synthetic monitoring and domain observability        | Operational — not a substitute |

When a high-level test finds a bug, reproduce it at the lowest useful level before fixing it. The focused regression test is the permanent guardrail; the high-level test is the discovery mechanism.

---

## Decision Guide

| Question                                                 | Answer → Action                                                                                          |
| -------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| Is this pure behavior or a wiring concern?               | Pure behavior → unit test; wiring → component/integration test                                           |
| Does the scenario cross a service boundary?              | Yes → contract test for consumer/provider expectations; keep E2E for one journey                         |
| Is this a critical user journey?                         | Write one E2E test, then push variations to lower layers                                                 |
| Do I need mocks, or can I use real collaborators?        | Real collaborators preferred; mocks only when the outgoing interaction itself is the behavior            |
| Is the test hard to write?                               | Treat that as design feedback; refactor before adding more doubles                                       |
| Does the test depend on timing or non-deterministic I/O? | Fix the design; fast tests must be deterministic                                                         |
| Have I seen this test fail when it should?               | No → inject an obvious bug, confirm the failure, revert it                                               |
| Would production behavior surprise us?                   | Add synthetic monitoring, domain observability, or exploratory investigation                             |
| Who's driving — human or AI agent?                       | Human → [TCRDD](references/tcrdd.md) micro-steps; Agent → test-first batches with separate trust signals |

---

## Testing With AI Coding Agents

Strict red/green/refactor exists to manage _human_ short-term memory. Agents have the opposite profile — large working memory, but prone to hallucination and to gaming the test rather than satisfying it. The cadence and trust model both need to adapt.

| Old assumption                               | Agent-era adjustment                                                              |
| -------------------------------------------- | --------------------------------------------------------------------------------- |
| Force micro-step TDD for tight feedback      | Let the agent write tests first, then implement in larger batches                 |
| The author can test their own code           | Separate test-writer from coder roles to avoid tests that codify the bug          |
| Code review is the primary catch-all         | Combine coverage, mutation testing, complexity metrics, and targeted human review |
| Acceptance tests are ordinary code artifacts | Treat them as immutable guardrails for the coding agent                           |
| Smaller diff is always better                | Prefer coherent test grouping over scattering tests for a smaller diff            |
| Production checks are optional               | Monitor prompt/output quality, drift, latency, and failure modes continuously     |

For the full pipeline and trust model, see [Testing With AI Coding Agents](references/ai-agent-testing.md). For LLM applications, also read [Martin Fowler's Testing Canon](references/martin-fowler-testing.md); to build evals or calibrate an LLM judge, use the `llm-evals` skill.

---

## Testing Anti-Patterns

| Anti-pattern                           | Problem                                              | Fix                                                                                                                                                     |
| -------------------------------------- | ---------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Over-mocking                           | Mocks hide integration bugs                          | Prefer real collaborators or fakes                                                                                                                      |
| Testing implementation                 | Tests break on refactor                              | Test observable behavior, not method call graphs                                                                                                        |
| Brittle/flaky tests                    | Results become noise                                 | Isolate state; control time, randomness, and async completion                                                                                           |
| Slow unit tests                        | Design is too coupled                                | Refactor the design, not the test                                                                                                                       |
| Top-heavy E2E suite                    | Diminishing returns; every variation pays full cost  | Keep one E2E path and push variations to lower layers                                                                                                   |
| Service boundary tested only by E2E    | Expensive and fragile                                | Add consumer-driven contract tests                                                                                                                      |
| Logic inside tests                     | The test can carry the same bug it should catch      | Use hardcoded expected values and no control flow                                                                                                       |
| Coverage treated as quality            | High coverage can still mean weak assertions         | Use coverage to find gaps; use mutation/contract tests to test strength                                                                                 |
| No production feedback loop            | Unknown failure modes remain invisible               | Add observability, synthetic monitoring, and exploratory testing                                                                                        |
| Skip legacy testing                    | Risk grows while refactoring                         | Build a characterization net before changing behavior                                                                                                   |
| AI agent tests its own code            | Tests codify the bug                                 | Separate test-writer and coder roles                                                                                                                    |
| Agent weakens acceptance tests to pass | The guardrail is defeated                            | Make acceptance tests immutable for the coding agent                                                                                                    |
| Testing architecture rules as behavior | Structural rules are not user-visible behavior       | Enforce architecture with static analysis; test observable outcomes                                                                                     |
| QA as the team's designated tester     | Feedback takes days; devs relax ("QA will catch it") | QA is a process: devs own their tests, acceptance tests are the dev/PM contract, the QA role coaches, explores and pushes limits (perf, security, a11y) |
| Coverage target as the KPI             | Output metric, gamed (Goodhart), dictates the means  | Track an outcome (production bugs → 0); let the team choose the test mix                                                                                |
| Test everything with TDD               | Law of the instrument                                | TDD where rules and edge cases are dense (the domain core, ~30% of the code); test-after elsewhere beats no tests                                       |

Legacy with no testable seams: build a **Golden Master** first. Add functional logs
("Paul's balance is €1,400 on 31/10") that capture behavior, iterate until coverage is
near 100% (necessary, not sufficient: paths matter), then refactor in tiny steps and
diff the logs after each one. Any difference is a regression (`meveillard`).

CLI tools and shell scripts: write [Cram](https://bitheap.org/cram/) tests. A `.t` file reads
like a terminal session (`  $ command` lines, expected output indented below, prose as
comments), so it is an executable README; `cram -i` rewrites mismatched output in place, a
snapshot workflow that keeps the doc current
([talk](https://www.youtube.com/watch?v=DPfiyHWbQ3c)).

---

## Integrated Example

**Before — hard to test (the design is the problem):**

```js
function sendOverdueReminders() {
  const users = db.query("SELECT * FROM users WHERE balance < 0");
  for (const user of users) {
    if (Date.now() - user.lastReminded > WEEK) {
      emailClient.send(user.email, "You owe us money");
    }
  }
}
```

This function forces a test to control a database, a clock, and an email client. The business rule — _who should be reminded_ — is buried inside the side effects.

**Diagnosis:** push I/O to the edges and keep the rule pure.

**After — pure core, I/O at the edge:**

```js
function usersToRemind(users, now) {
  return users.filter(
    (user) => user.balance < 0 && now - user.lastReminded > WEEK,
  );
}

function sendOverdueReminders() {
  for (const user of usersToRemind(db.allUsers(), Date.now())) {
    emailClient.send(user.email, "You owe us money");
  }
}
```

`usersToRemind([...], fixedNow)` is a one-line unit test with no doubles. The remaining shell is a thin integration concern. Hard-to-test became easy-to-test by changing the design, not by adding mocks.

---

## Read On Demand

| Read when                                                                            | File                                                                 |
| ------------------------------------------------------------------------------------ | -------------------------------------------------------------------- |
| Understanding the four cross-cutting testing principles                              | [Testing Principles](references/principles.md)                       |
| Auditing test quality against the 12 desiderata properties                           | [TestDesiderata — Quality Audit](references/testdesiderata.md)       |
| Reviewing tests for BDD compliance and structure                                     | [BDD Test Review](references/bdd-review.md)                          |
| Directing an AI coding agent: cadence, pipeline, backfilling tests, trust model      | [Testing With AI Coding Agents](references/ai-agent-testing.md)      |
| Choosing what to mock and what to assert; classicist vs mockist                      | [Mocks & Fragility](references/mocks-and-fragility.md)               |
| Removing mocks: value objects, data builders, matchers, hexagonal core, fakes        | [Avoiding Mocks](references/avoiding-mocks.md)                       |
| Auditing trustworthiness, maintainability, and readability                           | [Trustworthy & Maintainable Tests](references/trustworthy-tests.md)  |
| Distributing scenarios across test layers; integrated-test explosion; legacy triage  | [Test Strategy & Legacy Code](references/test-strategy.md)           |
| Testing async code, timers, events, or faking modules                                | [Async, Time & Module Faking](references/async-and-time.md)          |
| Applying Fowler-style portfolio, doubles, production feedback, and LLM practices     | [Martin Fowler's Testing Canon](references/martin-fowler-testing.md) |
| Identifying and writing smoke tests for CI gates (Hurl or curl)                      | [Smoke Tests](references/smoke-tests.md)                             |
| Red/green/refactor with auto-commit on green and auto-revert on failure (TCR/TCRDD)  | [TCRDD](references/tcrdd.md)                                         |
| Driving behavior from Given/When/Then scenarios; crap + mutation quality gates       | [Acceptance-Testing Workflow](references/acceptance-testing.md)      |
| Test styles, functional core, mocking boundaries, DB tests, anti-patterns (Khorikov) | [Unit-Testing Principles](references/unit-testing-principles.md)     |
| Test-first rhythm: fake it, triangulation, testable design, acceptance TDD (Koskela) | [TDD and ATDD](references/tdd-and-atdd.md)                           |
| Canon TDD steps, when TDD does not fit, pruning redundant tests, Saff Squeeze (Beck) | [Canon TDD](references/canon-tdd.md)                                 |
| Testing web APIs: risk-based checks, contracts, performance, security, SLOs          | [Web API Testing](references/web-api-testing.md)                     |
| Arrange-Act-Assert, mock objects, TDD notes from the c2 wiki                         | [XP Testing Practices](references/xp-testing-practices.md)           |
| Coaching a team in TDD/refactoring: learning hours, ensemble, katas, burnt teams     | [Technical Coaching](references/technical-coaching.md)               |

---

## Benchmark

Scenario: `.benchmarks/scenarios/testing-001-agent-test-strategy.md` · Run: 2026-08-31 · Log: `.benchmarks/runs/2026-08-31/testing-001-agent-test-strategy.json`

| Model             | Without | With | Delta |
| ----------------- | ------- | ---- | ----- |
| claude-opus-4-8   | 67%     | 100% | +33%  |
| claude-sonnet-4-6 | 100%    | 100% | +0%   |
| claude-haiku-4-5  | 67%     | 100% | +33%  |

> **PASS (run 2026-08-31)**. Opus and haiku +33; sonnet at ceiling. Gate per `.agents/skills/skill-optimizer/rules/release-gates.md`.

Scenario: `.benchmarks/scenarios/testing-001-agent-test-strategy.md` · Run: 2026-12-24, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-24-deepseek-v4.1-flash/out/testing-001-agent-test-strategy.*`

| Model                    | Without | With | Delta |
| ------------------------ | ------- | ---- | ----- |
| deepseek-v4.1-flash-1214 | 72%     | 94%  | +22%  |

> **PASS (run 2026-12-24)**. Baselines never name the shifted trust signal (coverage, mutation testing, complexity).

Scenario: `.benchmarks/scenarios/testing-002-simulation-and-explosion.md` · Run: 2026-12-27, deepseek-v4.1-flash-1214, graded by the same model · Log: `.benchmarks/runs/2026-12-27-okhravi/`

| Skill version                | Runs | Score |
| ---------------------------- | ---- | ----- |
| None                         | 3    | 95%   |
| Before integrated-test notes | 3    | 67%   |
| With integrated-test notes   | 3    | 95%   |

> **SOFT PASS (run 2026-12-27)**. The earlier skill scored below no skill here because answers skipped the cost of combinations; the new notes recover that but do not beat the baseline. Agent-strategy scenario: 94% before, 100% after.

Scenarios: `testing-002-simulation-and-explosion`, `testing-003-escaped-bug` · Run: 2026-12-27, deepseek-v4.1-flash-1214, graded by the same model, 3 runs · Log: `.benchmarks/runs/2026-12-27-podcast-tech/`

| Scenario                     | Without | Previous skill | With |
| ---------------------------- | ------- | -------------- | ---- |
| 002 simulation and explosion | not run | 90%            | 100% |
| 003 escaped bug              | 93%     | 100%           | 100% |

> **NEUTRAL (run 2026-12-27)**. No regression after the escaped-bug and learning-drill notes, but no measurable gain: scenario 003 was already at ceiling.
