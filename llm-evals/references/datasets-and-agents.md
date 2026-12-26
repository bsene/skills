# Datasets, agents, and RAG

## No labels? Start from the answer

Do not ask "what is the right answer to this question?". Choose the answer, then generate the input that
leads to it. Grading becomes a comparison in code. An Air Canada team used this on supplier contracts, with
scarce access to experts and no public benchmark ([talk](https://www.youtube.com/watch?v=c_SPW__jF9w)):

| Technique     | How                                                            | Check                         |
| ------------- | -------------------------------------------------------------- | ----------------------------- |
| Replay        | Take a past case and its known decision                        | Same decision                 |
| Plant         | Pick a rule, generate a document that breaks it                | The rule is flagged           |
| Break         | Take a good document, remove or alter one part                 | The gap is flagged            |
| Invariance    | Change what should not matter (names, order), or run it again  | Same result                   |
| Template grid | Fill an expert's template with a grid of values, valid and not | Flag exactly the invalid ones |
| Back-question | Pick a page, generate a question that it answers               | That page is retrieved        |

Always mix in clean cases, or an agent that flags everything scores 100%.

These tests show progress. They do not prove readiness: planted defects are cleaner than real ones. Use
expert feedback to write better cases, not only to patch the agent.

## What belongs in the set

- **Real inputs first**: production traces, support tickets, search logs. Remove personal data before storing them.
- **Coverage by slice** (intent, language, customer type, difficulty), reported per slice. An average hides a
  broken segment.
- **Cases where the right move is to refuse, ask, or do nothing.** Count over-triggering as a failure too:
  SonderMind aims for "more correct triggers", not more triggers
  ([talk](https://www.youtube.com/watch?v=O72p-rBb2bA)).
- **Nothing out of bounds.** Skip inputs your users will never send
  ([talk](https://www.youtube.com/watch?v=L8OoYeDI_ls)).

A useful record:

```json
{
  "id": "refund-014",
  "input": "...",
  "state": "fixtures/refund-014.json",
  "expect": { "tool": "escalate", "never": ["issue_refund"] },
  "slice": ["refund", "angry"],
  "source": "trace",
  "why": "Outside the 90-day window; the agent promised a refund"
}
```

## Simulated users

Multi-turn agents need someone to talk to. Give the simulator an intent, a hidden state, a persona, and a
stopping rule.

**A default model makes too kind a user.** It explains patiently and completely. Lyft's first simulation passed
over 90% of the time. Real users were terse and annoyed, and the score fell once the simulator was tuned on
real messages ([talk](https://www.youtube.com/watch?v=3z2uT5aDx_Y)). Without fine-tuning, give it real
messages as examples, cap its message length, and make it withhold details until asked. Then compare its
messages with real ones before believing any score.

## Side effects and state

- Give every run a **fresh, isolated environment**. Leftover files and earlier chats leak answers.
- **Never point an eval at live email, payments, or customer records.** Use a sandbox account or a
  synthetic copy of the user's setup. Pure mocks are fine for a single step, but too tidy for a full run.
- **Record the state the agent saw**, or query it as of that time, so an old trace can be replayed.
- **Inject failures**: a timeout, an empty result, a permission error. Check that the agent recovers and
  reports honestly.
- **Label infrastructure errors apart from agent failures.** Rate limits and container timeouts are neither
  a pass nor a fail. Exclude them, count them, and re-run.

## What to check as the system grows

| System          | Add                                                                    |
| --------------- | ---------------------------------------------------------------------- |
| Single prompt   | Final answer                                                           |
| Chain or RAG    | Each step: parsing, retrieval, then the answer given the right context |
| Router or graph | Branch choice, contracts between nodes, retries                        |
| Agent loop      | Distribution over k runs, final state, tool errors                     |
| Memory, skills  | Stale or wrong recall, trigger and non-trigger cases                   |

When you replace the architecture, keep the outcome cases and rewrite the step checks
([talk](https://www.youtube.com/watch?v=nxokqOq1imY)).

## RAG

- **Split the score.** Did retrieval return the needed passage? Given it, was the answer right? The two have
  different fixes.
- **Include aggregate questions** ("which team won most often?", "how many contracts expire in May?"). Top-k
  retrieval cannot answer them: two standard pipelines scored 5% and 11% on a 22-document corpus. Those questions
  need structured data and a query ([talk](https://www.youtube.com/watch?v=Ywl4LsvHKzU)).
- **Include unanswerable questions** and expect the system to say so.

## Switching models

1. Run the regression and aspirational sets on both models, k times, with cost and latency.
2. Read the flipped cases. Checks written from the old model's traces may encode its habits: loosen a
   path check only if the outcome is right, and record why.
3. Re-tune the prompt for the new model before rejecting it.
4. Roll out behind a flag.

Aim to have an answer within a day of a release. If that takes weeks, the evals are the bottleneck
([talk](https://www.youtube.com/watch?v=a4BV0gGmXgA)).

## Spending expert time

Review does not scale with traffic, so choose what gets reviewed. Anterior scores every live decision with a
label-free check, then sends the least certain and most consequential to clinicians; fewer than ten reviewers
cover tens of thousands of cases ([talk](https://www.youtube.com/watch?v=cZ5ZJy19KMo)). Show all the context on
one screen and ask for a verdict and a reason. Friction is why people stop looking at data.
