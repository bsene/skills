---
name: llm-evals
description: >
  Design, build, or review evals for LLM features and agents: error analysis on traces,
  datasets, code checks versus LLM judges, judge calibration, trajectory and outcome
  grading, pass^k reliability, sample size, CI gates, and production monitoring. Use when
  someone asks how to know whether a prompt, model, RAG, or agent change is better, trusts
  an "LLM as a judge" score, sees a 95-100% eval pass rate, has users complaining while
  evals are green, wants to switch models safely, or has no benchmark or labelled data.
  Triggers: "evals", "LLM judge", "golden dataset", "rubric", "hallucination score",
  "agent reliability", "prompt regression". Not for testing deterministic code or
  agent-written code (see `testing`). Also covers whether an agent skill (`SKILL.md`) helps or can be retired.
---

# LLM Evals

An eval answers one question: **can I ship this change?** If no score can block a release
or change a decision, delete it.

Distilled from practitioner talks at [AI Engineer](https://www.youtube.com/@aiDotEngineer).
Figures quoted here are the speakers' own, from their systems. Use them as warnings, not targets.

## Start from failures, not metrics

1. **Read traces first.** Take 50-100 real runs (or your own, before launch). For each, write
   pass or fail and one sentence saying why. A domain expert owns this verdict.
2. **Cluster the reasons** into a handful of failure modes. Count them.
3. **Write one check per failure mode**, most frequent or most harmful first. Rank by harm as
   well as frequency: a rare wrong refund promise outranks a common clumsy sentence.
4. **Fix, re-run, compare** case by case, not only the average.
5. **Feed new production failures back in**, chosen by a person. A thumbs-down can mean "correct,
   but I dislike the answer".

Do not start with a tool, or with off-the-shelf "helpfulness", "toxicity", or "hallucination"
scores. When helpfulness reads 0.5, nobody knows what to fix.

## Pick the cheapest grader that can see the failure

| The failure is visible in...                               | Grader                                      |
| ---------------------------------------------------------- | ------------------------------------------- |
| Output format, tool name, arguments, forbidden text, limit | Code assertion                              |
| Final state (row exists, test suite passes, email sent)    | Code check on the state, not on the answer  |
| Meaning, tone, policy compliance                           | LLM judge, binary, calibrated on labels     |
| Expert disagreement or high stakes                         | Human, with the judge choosing what to show |

Move failures **down** this ladder, towards determinism. Zed starts from a broad agent eval, narrows
it to a small stochastic test run 100-200 times with a pass threshold, then to an ordinary
deterministic test wherever the bug turns out to be in the parser, the diff, or a tool
([talk](https://www.youtube.com/watch?v=WXy8Yy9xGss)). Many "model" failures end there.

## Never trust an unmeasured judge

A judge is a classifier. Until you compare it with human labels, its score means nothing.

- ZoomInfo checked theirs on 500 production steps: right 65% of the time. It believed the agent's
  confident summary over the failed tool calls sitting beside it
  ([talk](https://www.youtube.com/watch?v=DQwcuXgAIA0)).
- The same web agent on the same benchmark scored 74% with the stock judge and about 38% with a
  verifier that agrees with humans about as often as they agree with each other ([talk](https://www.youtube.com/watch?v=xLxhT2ZI7UM)).

Minimum bar before a judge gates anything:

1. **Binary verdict** plus a reason, one failure mode per judge. No 1-5 scales.
2. **Evidence before narrative**: give it tool results and final state. Treat the agent's own
   report as a claim to check.
3. **About 100 human labels**, with enough fails to measure, split into prompt examples, a dev set
   to iterate on, and a **held-out test set** used once.
4. **Report recall on failures and precision**, not accuracy alone. If 90% of runs pass, a judge that
   always says "pass" is 90% accurate and useless.
5. **Compare with human-human agreement.** That is the realistic ceiling.

Prompts, evidence layout, rubric rules, and shadow rollout: [references/judges.md](references/judges.md).

## Grade agents on outcome, then diagnose with the path

- **Gate on the end state.** Requiring an exact tool sequence penalises a better model that takes
  another route. Zapier saw stronger models score worse for this reason
  ([talk](https://www.youtube.com/watch?v=blrovBxxN9o)).
- **Assert on the path only for rules**: must verify identity before refund, must never call
  `delete`, at most N calls, must recover from a tool error.
- **Run each case k times.** `pass@k` (at least one success) measures capability. `pass^k` (all k
  succeed) measures reliability, which is what users feel. At 80% per run, `pass@5` is 99.97% and
  `pass^5` is 33%.
- **Record cost and latency beside quality.** Equal quality at a tenth of the cost is a win the
  score alone hides.

Datasets without labels, simulated users, side effects, RAG: [references/datasets-and-agents.md](references/datasets-and-agents.md).
**Judging an agent skill (`SKILL.md`)**, whether it helps, triggers, or should be deleted: read
[references/evaluating-skills.md](references/evaluating-skills.md) first.

## Read scores with suspicion

- **100% means the eval is too easy**, not that the product is done. Keep two sets: **regression**
  (must stay near 100%, blocks merges) and **aspirational** (mostly failing today, shows when a new
  model unlocks something).
- **Small sets cannot see small gains.** 84% versus 88% on 50 cases is noise.

| To detect (80% power, 95% confidence) | Independent cases per variant |
| ------------------------------------- | ----------------------------- |
| 60% → 80%                             | ~80                           |
| 70% → 85%                             | ~120                          |
| 80% → 90%                             | ~200                          |
| 84% → 88%                             | ~1,200                        |

- **Compare on the same cases.** Running both variants on one set and studying the cases that flipped needs
  fewer than the table says. Repeating one case k times does not make k independent cases.
- **Zero failures in 100 runs** still allows a true failure rate of up to 3% (rule of three: 3/n).
- **Green evals, unhappy users**: the dataset or the judge has drifted. Sample fresh traces and
  re-label before touching the prompt.

## Wire it in

1. **Same code path**: the eval calls the production prompt, tools, and retrieval, not a copy.
   Inputs live in the dataset; what you vary (prompt, model, retriever) lives in the task.
2. **Every PR**: code checks and the regression set. **Nightly or before release**: judges,
   multi-turn simulations, k runs.
3. **Gate rule, written down before the run**: for example "every regression case still
   passes at least 9 runs in 10, the never-allowed actions occur 0 times, and judged policy violations do not rise".
4. **Release in stages**: shadow, then a small share of traffic (A/B on a real user metric), then all.
   Offline evals choose candidates; users decide.
5. **In production**: trace tool calls, errors, and inputs in a shape you can replay, and grade a
   sample. Spend human review where confidence is low or harm is high, plus a random slice so you
   notice failures nobody predicted.

## Answering a request

- **"Which eval tool?"** Answer with the failure modes to measure first. A script, a JSONL file, and
  the existing test runner are enough to start.
- **"We have no data."** Write answer-first cases (see the datasets reference), then replace them with real traces.
- **"Is this change better?"** Ask for n, runs per case, and the flipped cases before giving a verdict.
- **Reviewing an eval suite**: check in this order: does a score gate anything, is the judge calibrated,
  is the data real, is n big enough, does the grader see evidence.

## Anti-patterns

- One overall "quality" judge for everything.
- Tuning the judge on the same labels used to report its agreement.
- Asking a model for "50 test questions" and calling it a dataset.
- Turning every complaint into a case without a person deciding what should have happened.
- Loosening a check to get a merge through.
- Letting the evals stand still while the architecture gains tools, memory, or sub-agents.

## Benchmark

Scenario: `.benchmarks/scenarios/llm-evals-001-green-evals-angry-users.md` · Run: 2026-12-26, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-26-llm-evals/out/llm-evals-001-green-evals-angry-users.*`

| Model                    | Without | With | Delta |
| ------------------------ | ------- | ---- | ----- |
| deepseek-v4.1-flash-1214 | 71%     | 95%  | +24%  |

> **PASS (run 2026-12-26)**. The baseline already rejects the 50-case comparison and checks refunds against the system. It never repeats runs to measure reliability, nor says how to measure the judge. One skill run in three left the judge's labels unsplit.
