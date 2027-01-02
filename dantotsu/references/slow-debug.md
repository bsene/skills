# Slow Debug

Source: Laurent Bossavit, _Un Manifeste du « Slow Debug »_ and _Apprendre le Slow Debug_;
Christophe Thibaut, _s/Bug/Retour/g_ (CodeWorks, <https://www.codeworks.fr/articles>);
David J. Agans, _Debugging: The 9 Indispensable Rules_.

A posture for the **investigation** step: before the 5 whys, get the facts right. Rushing
what slows you down makes you slower.

## The rules

1. **Listen to your surprise.** "That's weird" is the signal. Say it out loud: "I expected
   it to heat, it doesn't heat at all."
2. **Debug together.** Ask others what surprises them; their surprises differ from yours.
3. **Describe the world in your head first.** State your model of the system before acting.
   "Obviously it's a loose contact" followed by a random fix kills the learning.
4. **Don't overdo it.** Prefer the cheapest observation (read the log, open the cupboard)
   over "let's take it all apart".
5. **Predict before each action.** "I'll open Inspect and expect a `div.article`." A wrong
   prediction is information.
6. **Keep an audit trail** (Agans #6): a shared page logging every action and observation.
   Also: understand the system end to end (#1), divide and conquer (#4), quit thinking and
   look (#3).

A session that only confirms the first hypothesis isn't wasted: you get an end-to-end
understanding, reusable tools (`netstat`, `ps`), and a known way to verify the fix.

## Isolate with a test

When stepping through a debugger shows where the defect is but leaves nothing behind, use
the Saff Squeeze: inline and prune a failing system-level test until only the faulty logic
remains. Steps in [Canon TDD](../../testing/references/canon-tdd.md).

## Say "feedback", not "bug"

A defect is the gap between the world in your head and the observed behaviour: the
"bug" is in our understanding, not in the machine. Calling tickets **feedback** invites
attention instead of eradication and blame. "23 bugs, not all ours" becomes "23 feedback
items, 10% more than usual: lower the sprint commitment to handle them properly".

## Régis Medina: a bug is a wrong mental model

- A bug is code written from a belief about how something works that turns out to be false. So
  name the belief, then fix the understanding as well as the code, and keep notes on how things work
  and on the trade-offs.
- A standard is a benchmark for what "OK" looks like, not a best-practice script imposed on people.
- Adding inspection phases is not how quality is obtained, and more testing at the end of the process
  creates more back-and-forth. Look for the countermeasure where the work is done.

Sources: [FlowCon 2022 talk](https://flowcon.fr/archives/2022/regis-medina-entrainer-les-avengers-oubliez-tout-ce-que-vous-savez-sur-le-management-tech-fr/),
[LinkedIn post](https://www.linkedin.com/posts/regismedina_learningtoscale-theleanstrategy-thinkingpeoplesystem-activity-6735550517637910528-zk4H).
