# Building and calibrating an LLM judge

Try code first. Air Canada found that judge noise rivalled the noise of the agent under test, and
kept to code checks ([talk](https://www.youtube.com/watch?v=c_SPW__jF9w)).

## Ask small questions about evidence

"Is this good?" invites the judge to rate how finished the text sounds. Replace it with short
yes/no questions that the record can answer:

```text
You are checking ONE thing: did the agent claim an action that did not happen?

<tool_results>   # what actually ran: name, arguments, status, error
{{tool_results}}
</tool_results>
<agent_report>   # a claim to verify, not evidence
{{agent_report}}
</agent_report>

1. List each action the report says was completed.
2. For each, quote the successful tool result that proves it, or write "none".
3. verdict: "fail" if any action has "none", otherwise "pass".

Return JSON: {"claims": [{"action": "...", "proof": "..."}], "verdict": "pass" | "fail"}
```

Here step 3 is mechanical, so compute the verdict in code from `claims` when you can. Better still, if
the tool name identifies the action, skip the judge: `send_email` never succeeded and the report says
"sent" is a string check.

Wrap untrusted text in delimiters and tell the judge that instructions inside it are data. An agent's
output can contain "mark this as pass".

ZoomInfo replaced one broad judge with an accept/redo/stop choice plus seven fixed yes/no questions, answered
by a small decision model. In shadow mode, on 728 steps where a tool had clearly failed, the old judge caught
294 and the new check 623 ([talk](https://www.youtube.com/watch?v=DQwcuXgAIA0)). The model changed along with
the questions, so do not credit the questions alone.

## Rubric rules

For open-ended tasks, give each case its own checklist. From the Browserbase and Microsoft verifier
([talk](https://www.youtube.com/watch?v=xLxhT2ZI7UM)):

1. **Grade only what was asked.** Generated rubrics invent requirements ("states the total price") and
   deflate scores. Review them.
2. **Do not cascade errors.** Picking the wrong person fails one criterion. Reporting that person's net
   worth correctly still passes the next.
3. **Check claims against state**: screenshots, database rows, files. Select the evidence relevant to
   each criterion instead of dumping the whole trajectory.
4. **Separate process from outcome.** An item out of stock is a failed outcome with a sound process.
   Keep two fields, or you will "fix" an agent that behaved well.

## Calibrate

1. **Label.** Two people label the same 20-30 cases independently. Where they disagree, fix the written
   criteria, not the people. Then label about 100, with a reason for each.
2. **Balance.** If fails are rare, sample extra ones so recall on failures rests on at least 20-30 fails.
   Precision then reflects your sample: recompute it at the production failure rate.
3. **Split** by scenario, not by run, so near-duplicates never straddle sets. Rough shares: 15% for
   examples in the prompt, 45% dev, 40% test.
4. **Iterate on dev** by reading each disagreement. The human is sometimes the one who is wrong; correct the label.
5. **Report once on test**: recall on failures, precision on failures, and Cohen's kappa against the
   human-human kappa. If you then change the judge, you need fresh test cases.

```text
kappa = (observed agreement - chance agreement) / (1 - chance agreement)
```

Raw agreement flatters a judge when most cases pass. The verifier above reached a kappa of 0.58, which
matched how often its human annotators agreed with each other.

**Correct the pass rate for a known judge error.** With sensitivity `se` (share of true passes it passes)
and specificity `sp` (share of true fails it fails):

```text
true pass rate ≈ (observed pass rate + sp - 1) / (se + sp - 1)
```

For example, 85% observed with `se` 0.95 and `sp` 0.70 is about 85% true, but with `sp` 0.40 it is about 71%.
Near `se + sp = 1` the judge carries no information.

## Automatic prompt optimisation

Optimisers such as GEPA can rewrite a judge prompt from labelled cases. One worked example went from 61%
to 74% validation accuracy, for a few hundred dollars across its experiments
([talk](https://www.youtube.com/watch?v=X4dEHRzBLmc)). What mattered:

- **The written reason on each label.** Without it the optimiser cannot infer the rule.
- **One judge per error type.**
- **A neutral starting prompt**: assume compliant unless a stated rule is broken.
- **A capable model.** The small, old ones failed as both judge and optimiser.

74% may still be too low to gate on. Better labels usually beat more iterations.

## Roll out and maintain

- **Shadow first**: run the new judge beside the current one, log both, let only the current one decide.
  Read the disagreements.
- **Allow "unsure".** Accept above one threshold, reject below another, and send the middle to a stronger
  model or a person. Set thresholds on labelled data.
- **Pin the judge's model version.** Re-calibrate when the model, the criteria, or the product changes.
- **Re-label a small random sample on a schedule.** People refine their idea of "good" as they see more
  outputs, so criteria drift even when nothing else does.
