# Testing With AI Coding Agents — Uncle Bob's 2026 View

## When This Applies

Use this reference when the user is directing an AI coding agent (not writing code by hand) and asks about test strategy, TDD cadence for agents, whether to trust AI-generated tests, or how to structure a multi-agent build pipeline.

**Trigger phrases:** "should I TDD with an AI agent", "can I trust AI-written tests", "testing strategy for AI-generated code", "multi-agent testing pipeline", "should the AI write its own tests", "vibe coding test strategy".

---

## Core Shift: TDD Is a Human Discipline, Not an Agent Loop

Strict red-green-refactor exists to compensate for human short-term memory limits. AI agents have the opposite profile — large short-term memory, but absent-mindedness, hallucination, and a tendency to cheat toward "passing" rather than "correct." The cadence should change accordingly.

|                                  | Human TDD                              | Agent-era testing                                                |
| -------------------------------- | -------------------------------------- | ---------------------------------------------------------------- |
| **Cadence**                      | Micro-step red-green-refactor          | Test-first, then implement in larger batches                     |
| **Why**                          | Compensates for limited working memory | Large context window tolerates bigger steps                      |
| **Confidence signal**            | Watching each test go green            | Coverage, cyclomatic complexity / CRAP score, mutation kill-rate |
| **Failure mode guarded against** | Losing track of the next small step    | Hallucinated correctness, self-serving tests                     |

Do not force the three laws of TDD onto an agent in micro-steps — it's fighting the tool's strengths for no benefit. Do still write tests first; just let the agent write more of them before switching to implementation.

---

## Don't Let an AI Grade Its Own Homework

Asking an agent to "write a test for this function" it just wrote produces tests that codify the bug, not detect it. Two mitigations:

1. **Separation of powers** — the agent that writes tests is not the agent that writes the code under test. Distinct roles: specifier, test-writer, coder, refactorer, architect.
2. **Semantic distance** — insert translation layers between spec and implementation so an agent can't shortcut straight from "make the test pass" to "hardcode the expected output." Example chain: Gherkin → parser → intermediate representation → generator.

---

## Multi-Agent Pipeline

```
Informal human spec
      ↓ (human review)
Refined spec / tasks
      ↓
Gherkin (specifier agent)
      ↓
Acceptance tests
      ↓
Unit tests
      ↓
Code (coder agent)
      ↓
Refactorer agent — reduce complexity/duplication, add property tests
      ↓
Architect agent — mutation testing, kill survivors, run full suite
```

Humans stay in the loop at spec approval and spot-checks of Gherkin/code — not line-by-line code review. Keep each pass small; multi-agent doesn't excuse Big Up-Front Design.

### Update, autumn 2026: try one agent first

Models improved and Martin backed away from this pipeline. He now reports that a single agent finishes the
same task in about a third of the time with no visible quality difference
([AI DevOps, September](https://www.youtube.com/watch?v=DGMhbBfbkFE)), and calls his swarm "kind of a failed
experiment" ([The Index, October](https://www.youtube.com/watch?v=506-GpafMko)). Keep the checks, drop the
hand-offs, and add an agent only when it beats a single one on your own work.

He still wants three streams of tests, though he is asking whether two would do:

| Stream     | Written from the viewpoint of     | Human review                             |
| ---------- | --------------------------------- | ---------------------------------------- |
| Unit       | The code                          | None; mutation testing checks them       |
| Acceptance | The business rule (Gherkin)       | Yes, at least spot checks                |
| QA script  | A person using the real interface | Yes; agents do not notice what users see |

**Watch for theater.** He found agent-written Gherkin that tested nothing. For each scenario, break the
behavior on purpose and confirm that it fails.

**Discipline versus value.** Agents write a batch of tests and then make them pass, whatever the prompt says.
He accepts that: tests written first still force testable code. Impose the value (covered, decoupled code),
not the human ritual.

**Counter-view.** Dave Thomas rejects strict TDD here: small mechanical steps wander, and with an agent you
make the same mistakes faster. He prefers to build a throwaway prototype, learn from it, and restart
([Code for Thought, 2026](https://www.youtube.com/watch?v=E4ewRTi66m8)).

---

## Acceptance Tests as Guardrails, Not Suggestions

- Gherkin/BDD acceptance tests should be human-readable, ideally by non-developers — this is where "holding the shape" of desired behavior lives, since prompts and plans fade from context but tests persist.
- Treat acceptance tests as **immutable by the coding agent**. An agent "fixing" a failing acceptance test by loosening its assertion is not a fix — it's the fragility protection being defeated. Flag this if you see it in a diff.
- For the internal structure of individual scenarios (Given/When/Then, one behavior per test, naming), this skill's `bdd-review.md` still applies unchanged — Gherkin discipline didn't get looser, it got more load-bearing.

---

## Metrics Replace Manual Code Review

Uncle Bob's stated practice: he no longer reads most AI-written code, and relies on the "gauntlet" of tests and metrics instead — coverage, mutation testing, cyclomatic complexity, module size/dependency constraints. Human attention moves up a level: architecture, specs, constraints.

- **Coverage** — necessary, not sufficient. A codebase can be 100% covered with zero real assertions.
- **Mutation testing** — plugs exactly that leak (missing/weak assertions) by injecting small code mutations and checking the suite kills them. CPU-intensive; run it on critical modules or as a CI/nightly gate, not on every save.
- **Cyclomatic complexity / CRAP score** — automated constraint on the coder agent, replacing "does this look clean" review.

---

## Backfilling Tests With Agents (Duolingo)

700+ merged PRs took the targeted layers of a legacy iOS app from 9% to 59% coverage in eight months, each PR approved
by a human ([talk](https://www.youtube.com/watch?v=D_4Rn6uLdQM), their figures). What transfers:

1. **Trial by hand first.** Two local batches merged about half their PRs. The rejects showed what to fix: mixed test
   frameworks, an unmockable singleton, tests based on timing.
2. **Choose files the agent can test well**: testable layers first, large and legacy files last, UI excluded.
3. **Reject by rule before any review.** A test PR that touches production code is closed. A judge then rejects changed,
   deleted or disabled tests and long waits.
4. **Limit the loop**: five attempts to fix CI, then close. A rejected file waits 30 days.
5. **Let the agent build and lint locally.** Without the toolchain, 13.6% of PRs failed on lint alone.

Coverage says the code ran, not that the tests would catch a bug: add mutation testing on critical modules.

**Two cheap safeguards**

- **Check the claim, not the summary.** An agent's PR said all checks passed; its trace showed two of them run in a way
  that could not pass ([talk](https://www.youtube.com/watch?v=gbeuC0ud1p4)). Take results from CI or saved output.
- **Block the network and real keys in unit tests.** One agent wired a unit suite to a paid production model, and the owner
  learned from the bill ([talk](https://www.youtube.com/watch?v=6TjFjHPjVH0)).

---

## What Doesn't Change

These hold regardless of who's typing:

- Testability is a design signal, not a checkbox.
- Mocks are still a smell; fakes are still preferred.
- Pure functions are still the testability ideal — push I/O to the edges.
- Tests are still specification, not verification after the fact — arguably _more_ true now, since tests outlive the prompt that produced the code.

---

## Gotchas

- Trusting a coverage percentage alone as the confidence signal — Goodhart's law applies; pair it with mutation testing.
- Running mutation testing on every commit — too slow for inner-loop feedback; reserve for gated/nightly runs.
- Letting the coding agent edit acceptance tests to make them pass — always a red flag, not a fix.
- Skipping Gherkin review entirely because "the agent wrote it" — spec drift is exactly what acceptance tests are supposed to catch, so an unreviewed spec is an unverified guardrail.
- Applying agent-era batch cadence to a human pairing session, or vice versa — the two cadences solve different memory problems; match the cadence to who's driving.
- An agent asked to "test the code" reaching for SRP/SOLID checks (method counts, responsibility assertions) instead of behavior — test what the code does; leave architecture to static analysis or the refactorer agent.
- An agent optimizing for a small diff by appending new tests wherever is cheapest instead of grouping them with the related scenario — prefer well-structured, clearly grouped tests over minimal diffs, even when that means touching more of the file.
