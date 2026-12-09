# Architecture Follow-Ups and Design-Level Event Storming

Source: Philippe Bourgau, posts 9–19 of _Squash BDUF with Event Storming_ and the
_Design-Level Event Storming_ series
(<https://philippe.bourgau.net/drafting-a-functional-architecture-vision-with-ddd-event-storming-part-1/>,
<https://philippe.bourgau.net/why-should-we-use-design-level-event-storming-for-ddd/>).

All activities reuse the Big Picture board and need its shared knowledge. Run them the
next day; start the technical ones in the morning while people are fresh, with business
people still in the room (most choices have organisational consequences).

## 1. Bounded contexts

Clusters of events are proto-contexts. With a volunteer, wool string, scissors and tape,
walk the board left to right, agree boundaries, ask the room for names (`-ing` works:
shopping, billing, delivering). The same word (an "order") means different things per
context: specialise the definitions.

## 2. Core, supporting, generic (build or buy)

| Kind             | What                                                                          | Strategy                                    |
| ---------------- | ----------------------------------------------------------------------------- | ------------------------------------------- |
| **Core** ❤       | Competitive advantage, specific to the business                               | Build in-house, best people, maximum focus  |
| **Generic** 🅖    | Same in every industry                                                        | Buy or reuse                                |
| **Supporting** 🅢 | Too specific to buy, not differentiating (admin, config, in-house frameworks) | Outsource, juniors, or looser quality rules |

Classify one context together, then hand out post-its; disagreements become problems.
Then **shrink the core**: extract non-core parts into new contexts. Payoff example: a
team dropped a big refactoring that wasn't touching their core.

## 3. Upstream / downstream

In a relationship, upstream has the decision power (priority, quality, budget) and
downstream complies. Power can come from bad reasons: untouchable legacy, a public API a
big customer won't migrate from, the boss's own code. **Core contexts must be upstream.**
Developers confuse this with code dependencies; clarify. Mark each relationship with a
post-it on the boundary (or on a string between distant contexts).

## 4. Relationship patterns via two stories

Introduce Evans's context-mapping patterns through stories with radars (ease of
organisation, ease of coding, ease of maintenance, decoupling):

- **College-dropout startup** (simple patterns only): big ball of mud, separate ways,
  conformist, customer/supplier, inner source.
- **Veteran startup** (adds): partnership, shared kernel, anti-corruption layer, open host
  service, published language. Patterns stack (OHS + ACL, customer/supplier + inner source).

Consider excluding partnership and shared kernel (costly synchronisation). Know DDD or
bring an ally for this step. Close with a ROTI and a paper copy of the architecture draft.
Outcome: explicit agreements between teams, and a compass for refactoring (it also tells
you where a test double belongs).

## 5. Evolutionary path

The veteran architecture is the **target**, the dropout one the **start**; same boundaries,
so you can migrate. Keep it simple but never skip what keeps refactoring possible:
**modularity** aligned with future service boundaries, and **fast tests**. Refactor in the
direction of the vision; practise incremental refactoring in coding dojos.

## 6. NFR check and services

For 3 performance-critical use cases: explain it, estimate user-level requirements, walk
the events, estimate messages through each API (number, size, frequency). OK → proceed;
not OK → redesign; unknown → a **prototype question** on a pink post-it ("can we handle N
messages of size S at frequency F?"). The prototype tests that question only, with fake
messages, and stops at the first option that fits.

Then draft process/service boundaries, but **don't jump to microservices** (hard to
operate, to refactor, to keep consistent; technology silos). Alternatives first: modular
monolith, more instances, a few coarse services, same code with several entry points, a
simple pub/sub bus. Stay "microservice-ready".

## 7. Rewrite vs refactor

Big-bang drop-in rewrites are risky, late and exhausting; the answer is usually hybrid.
Activity: post one coloured post-it per file (or directory) on a map of the current
structure; next to it, an empty map of the target contexts; attendees move each file to
where it belongs. Good overlap → refactor. Scattered colours → incremental rewrite of a
subsystem (put it behind an API + ACL, then strangler / canary). Small system with new
ideas → a new product.

## 8. Team boundaries (Conway)

Map teams to the **target** system, not the current one. In front of the board: present
team principles, brainstorm team boundaries (wool), list skills per team, bring everyone
in, show current teams, let people self-organise, draw the result. Include everyone (or
volunteers from every team and job); repeat once or twice a year (dynamic re-teaming;
typically only ~20% move).

## Design-Level Event Storming

Tactical design inside one context; developers should be able to code right after. Suits
event-sourced/CQRS systems but finds aggregates in any design. Prerequisite: shared
context (a Big Picture, a jelled team, or an existing event-based system).

Show Brandolini's **"picture that explains everything"**: actor/policy → command →
aggregate or external system → event → read model (+ UX) → actor/policy. From now on,
everything said goes on the board.

1. **Events**: copy them from the Big Picture, or rerun generation/sorting/actors/
   storytelling on this context.
2. **Commands**: prefix every event with its command ("Book trade" → "Trade booked").
3. **Actor or policy** before each command. Policy = "whenever _event_, then _command_"
   (lilac). Keep manual automation as a policy, not a dumb actor.
4. **Empty read models** (green) and **UX mock-ups** (white) before each actor.
5. **Fill them**: what does the actor need to see to decide? Sketch the screen.
6. **External systems** between command and event; other contexts count as external.
7. **Empty aggregates** (large yellow) wherever no external system raised the event.
8. **Fill them as "business rules"**: preconditions, postconditions, invariants. The key
   discussion.
9. **Name aggregates last**: break chronology, stack rules over the same data, name each stack.

Afterwards: highlight (shrink) the core, capture views, run Example Mapping on the
business rules, and **build it** (walking skeleton). Keep extending the board: insertions
eat space. Don't refine for a week; build and come back.
