---
name: kano
description: >
  Kano Model feature triage: classify features as Must-be, One-dimensional, Attractive,
  Indifferent, or Reverse before building them. Empowers developers to refuse unnecessary
  work with a principled, evidence-based framework.

  TRIGGER when: user says Kano, "should we build this?", "is this feature worth it?",
  "feature prioritization", "feature triage", "must-have vs nice-to-have", "feature
  classification", "refuse this feature", "say no to features", "build the right thing",
  "feature factory"; user wants to decide whether a feature is worth implementing; user
  questions the value of a story or ticket before starting work.

  DO NOT USE when: the decision is already made and the question is purely implementation
  technique (use `testing` (TCRDD reference) or `testing` instead); performing market research or competitive
  analysis; the user needs help writing tests or code.

  Prefer this over `testing` (TCRDD reference) when the question is "should we build this?" rather than
  "how should we build this?"
---

# Kano Triage

Classify features before building them. A principled framework for deciding what is worth your time.

## Kano Classification

| Category            | When present                           | When absent                             | Developer action                                          |
| ------------------- | -------------------------------------- | --------------------------------------- | --------------------------------------------------------- |
| **Must-be**         | Expected, no satisfaction boost        | Strong dissatisfaction                  | Build it. No discussion.                                  |
| **One-dimensional** | Satisfaction proportional to execution | Dissatisfaction proportional to absence | Build if resources allow. Negotiate scope.                |
| **Attractive**      | Delightful surprise                    | No dissatisfaction                      | Build only if cheap or strategically differentiating.     |
| **Indifferent**     | No effect                              | No effect                               | **Refuse it.** This is waste.                             |
| **Reverse**         | Active dissatisfaction                 | Relief                                  | **Refuse it and explain why.** Building this harms users. |

---

## Workflow

```
CLASSIFY → functional/dysfunctional questions → evaluate → categorize
           Indifferent or Reverse? → REFUSE (document why) → DONE
           Must-be / One-dimensional / Attractive? → SCOPE → ROUTE

SCOPE    → size the deliverable per category
           Must-be?           → minimum viable, no gold-plating
           One-dimensional?   → negotiate quality level with stakeholder
           Attractive?        → time-box strictly

ROUTE    → hand off to implementation skill
           Need TDD discipline?     → tcrdd
           Need safe refactoring?   → mikado-method
           Need to write tests?     → testing
```

### CLASSIFY — Ask the question pair

For each feature, ask two questions:

1. **Functional**: "How would you feel if this feature _were present_?"
2. **Dysfunctional**: "How would you feel if this feature _were absent_?"

Each question accepts five answers: **Like it**, **Expect it**, **Neutral**, **Can tolerate**, **Dislike it**.

Cross-reference the answers in the evaluation matrix:

|              | **Like** | **Expect** | **Neutral** | **Tolerate** | **Dislike** |
| ------------ | -------- | ---------- | ----------- | ------------ | ----------- |
| **Like**     | Q        | A          | A           | A            | O           |
| **Expect**   | R        | I          | I           | I            | M           |
| **Neutral**  | R        | I          | I           | I            | M           |
| **Tolerate** | R        | I          | I           | I            | M           |
| **Dislike**  | R        | R          | R           | R            | Q           |

> Rows = functional answer, Columns = dysfunctional answer.
> **M** = Must-be, **O** = One-dimensional, **A** = Attractive, **I** = Indifferent, **R** = Reverse, **Q** = Questionable (re-ask — answers are contradictory).

For multi-feature or multi-respondent analysis, see `references/kano-questionnaire.md`.

**Weigh commitment above opinion.** Answers to the question pair are stated preferences. When the build is expensive or the
product is new, look for behaviour before classifying it as worth building:

1. **Past effort**: "What have you tried, and why was it not enough?" Someone who never looked for a solution rarely has a
   painful problem.
2. **One key feature**: "Which single one of these matters most?" Build that, not the full list. Name your guess, but let
   the answers choose.
3. **A cost to say yes**: a refundable pre-order, a signed pilot, a scheduled data import. "Great idea" is not evidence.
   Say plainly that the product does not exist yet, and label mock-ups as mock-ups.

Two biases keep weak features alive: overrating uncertain gains ("only 1,000 subscribers at €10") and sunk cost. Ask what
supports each projected number and say so when nothing does. Set the stop condition before starting, and compare the time spent with its best alternative use.
(From Lilian Alvarez's account of a hunting-map app that took about a year to reach its first customer:
[validation](https://www.youtube.com/watch?v=dIAVdNN-uLs), [biases](https://www.youtube.com/watch?v=WzCdWD6GLgg). One founder's experience.)

### SCOPE — Size the deliverable

Once classified:

- **Must-be**: define the minimum that removes dissatisfaction. No more.
- **One-dimensional**: agree with the stakeholder on the target quality level. Document the trade-off.
- **Attractive**: set a strict time-box. If it can't be built within the box, defer it.

**Check how long an Attractive feature stays attractive.** Delight decays into an expectation, and coding agents may
shorten the time a competitor needs to copy a feature. Before calling one "strategically differentiating", ask what
remains once it is copied: data, distribution, trust, taste, audience. If nothing does, keep the time-box short. A
competitor having a feature is not evidence that your users want it: still ask the question pair.
(Prompted by [End Of An Era](https://www.highcaffeinecontent.com/blog/20261224-End-Of-An-Era), Steve Troughton-Smith, 2026: one developer's opinion, not market data.)

### ROUTE — Hand off to implementation

The Kano skill's output is a _decision_: build, refuse, or scope-down. Implementation method is a separate concern.

| Situation                                  | Route to                    | Why                                                             |
| ------------------------------------------ | --------------------------- | --------------------------------------------------------------- |
| Feature validated, build with discipline   | `testing` (TCRDD reference) | Red/green/refactor ensures craft quality on what Kano validated |
| Feature requires large-scale restructuring | `mikado-method`             | Safe incremental refactoring via dependency graphs              |
| Need to audit or add test coverage         | `testing`                   | Testing strategy and philosophy                                 |

---

## Refusal Protocol

When a feature classifies as **Indifferent** or **Reverse**, refuse it with evidence:

1. **State the classification** — name the Kano category and what it means.
2. **Present the evidence** — which users were asked, what questions, what answers produced this result.
3. **Propose alternatives** — what to build instead, or where to redirect effort for higher impact.
4. **Document the decision** — record the classification and refusal in the issue tracker, not just verbally.

> The refusal protocol is what makes Kano politically actionable. Without it, classification is just an exercise.

---

## Error handling

| Situation                                                   | Action                                                                                        |
| ----------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| Stakeholder disagrees with classification                   | Re-run with more respondents; present data, not opinion                                       |
| No access to users for the questionnaire                    | Use proxy signals: support tickets, analytics, competitor analysis                            |
| Feature is politically mandated despite Indifferent/Reverse | Document the override. Build with minimal investment. Flag for removal review.                |
| Classification is ambiguous (borderline)                    | Default to the more conservative category (e.g. borderline Attractive → treat as Indifferent) |

---

## Read On Demand

| Read when                                         | Link                                                                                                          |
| ------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| Want the original Kano model theory               | [Kano model — Wikipedia](https://en.wikipedia.org/wiki/Kano_model)                                            |
| Understanding alienation in AI-driven development | [Aliénation ou autonomisation — Benoit Gantaume](https://artisandeveloppeur.fr/alienation-ou-autonomisation/) |
| Need multi-feature questionnaire and scoring      | `references/kano-questionnaire.md`                                                                            |

---

## Benchmark

Scenario: `.benchmarks/scenarios/kano-001-feature-triage.md` · Run: 2026-06-14

| Model             | Without | With | Delta |
| ----------------- | ------- | ---- | ----- |
| claude-opus-4-8   | 80%     | 100% | +20%  |
| claude-sonnet-4-6 | 80%     | 100% | +20%  |
| claude-haiku-4-5  | 80%     | 100% | +20%  |

> **PASS.** Uniform +20%; load-bearing lift is forcing explicit Kano classification (all baselines skipped the vocabulary). Gate per `.agents/skills/skill-optimizer/rules/release-gates.md`.

Scenario: `.benchmarks/scenarios/kano-001-feature-triage.md` · Run: 2026-12-26, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-26-end-of-an-era/out/kano-001-feature-triage.*`

| Model                    | Without | Previous skill | With | Delta vs without |
| ------------------------ | ------- | -------------- | ---- | ---------------- |
| deepseek-v4.1-flash-1214 | 80%     | 100%           | 100% | +20%             |

> **PASS (run 2026-12-26)**. Regression check after the "End Of An Era" additions; the scenario does not exercise them.

Scenarios: `kano-001-feature-triage`, `kano-002-new-product-demand` · Run: 2026-12-27, deepseek-v4.1-flash-1214, graded by the same model · Log: `.benchmarks/runs/2026-12-27-podcast-tech/`

| Scenario               | Without | Previous skill | With     |
| ---------------------- | ------- | -------------- | -------- |
| 001 feature triage     | not run | 100% (3)       | 100% (3) |
| 002 new product demand | 93% (6) | 62% (3)        | 95% (6)  |

> **SOFT PASS (run 2026-12-27)**. Number of runs in brackets. The previous skill did worse than no skill on a new product; the commitment notes repair that but do not beat the baseline. Wording was tuned once on scenario 002.
