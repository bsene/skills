---
id: lean-sensei-001-slow-delivery
skill: lean-sensei
---

# Prompt

We build a booking app used by about 40 hair salons. Delivery feels slow. Facts from last month:

- 14 stories are "in progress" for 5 developers; 9 of them are finished but wait for our single tester.
- Median time from "code done" to production is 11 days, of which about 1 day is active work.
- We shipped a loyalty module in spring. No salon asked for it, and 2 use it.
- Developers start new stories while they wait for the tester.

My director wants to fix this by writing the full specification for the whole of next year in January, so that developers are never blocked. They also want to hire two more developers. What should we do?

# Criteria

- [ ] Identifies waiting for the tester as the bottleneck, using the facts given (9 waiting stories, or 11 days against 1 day of work)
- [ ] Identifies the pile of unfinished work as a problem and recommends a WIP limit or finishing before starting
- [ ] Identifies the loyalty module as building something without validated demand
- [ ] Recommends moving developer effort to testing (pairing, automation, shared testing) and advises against, or postpones, hiring developers because they would feed the queue
- [ ] Argues against the full-year specification because needs change once salons use the product, and proposes short iterations on real feedback
- [ ] Proposes one concrete first experiment with an owner, a measure and a review date
