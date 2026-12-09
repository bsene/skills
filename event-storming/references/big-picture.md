# Big Picture Event Storming: Preparation, Agenda, Facilitation

Source: Philippe Bourgau's Event Storming posts
(<https://philippe.bourgau.net/how-to-prepare-a-ddd-big-picture-event-storming-workshop/>,
agenda parts 1–3, _4 tips_, _21 more Event Storming tips_).

## Preparation

- **Sponsorship**: influential people back it and share one goal for the session. It
  should become the group's initiative, not yours.
- **Scope**: agree 1–2 concrete use cases with sponsors and experts; new concerns can join
  during the session if the group decides. Prepare a **seed domain event** from the
  middle of the story, clear to everyone ("An order was paid").
- **Audience**: ~50% domain experts, 50% technical people. B2B with no real customers in
  the room → give in-house experts **business roles** to play.
- **Learning material**: send domain primers beforehand; newcomers otherwise drown.
- **Existing product**: open with a 30-minute brief (business, domain, architecture, scope).

## Room checklist

- A wall of ~8 m (a quiet room; corridors get traffic), covered with a paper roll so the
  board can move and grow ("infinite design space").
- **Visual agenda** on another wall: reassures first-timers, shows the rules.
- Post-its: lots of orange (~one stack each), pink, large yellow, small yellow, blue.
  Sharpies.
- No chairs, no meeting table; one small table for supplies. Food and drinks.
- Arrive 30 min early to set up.

## Legend (as used in these posts)

| Colour        | Meaning                                                       |
| ------------- | ------------------------------------------------------------- |
| Orange        | Domain event, past tense                                      |
| Large yellow  | Definition (ubiquitous language)                              |
| Pink / purple | Problem: unanswered question, something wrong, a topic to dig |
| Small yellow  | Actor (person with a role), at the start of a chain of events |
| Blue          | External system                                               |

Colours vary across teams. Keep the legend posted and don't invent new post-it types:
people ignore them. Decisions go on a flip chart instead.

## Agenda

1. **Room** set up.
2. **Physical energizer**: breaks normal meeting habits and raises energy.
3. **Brief**: goal (shrink months of BDUF into days; chaotic, adjust as needed), scope, use
   cases, seed event, legend, rules (domain language, 5-min break every 50 min).
4. **Generation** (~25 min): everyone sticks any event they can think of, alone; you stick
   the seed event first. Move on when the rate drops.
5. **Sorting**: the group orders events chronologically and has to talk. Swim-lanes for
   alternatives, vertical alignment for branches, duplicates for loops. Definitions and
   problems pour in.
6. **Actors and external systems**: one actor at the start of each chain is enough.
7. **Storytelling**: volunteers narrate left to right; the audience flags gaps; fix
   events; park big issues as problems. Rotate narrators.
8. **Reverse storytelling**: from the end, keep asking "what could have triggered this?".
   Very productive.
9. **Closing**: outcomes (shared understanding, problems = quick wins, definitions), agree
   next steps with owners, ROTI.

## Facilitation tips

- **Pomodoro ×2**: 50 min work / 5 min break, long break every 2. Use breaks to check
  with key people and re-plan; after storytelling the agenda is flexible.
- **ROTI every 2 h**; **re-narrate** for latecomers at the start of each 2-hour chunk.
- **State "sharing first, learning second"**: experts otherwise report they "learned
  nothing".
- **Play the silliest person in the room** (candid questions); hand it to someone else if
  facilitating is enough work. A newcomer is the ideal **definitions collector**: they
  spot every buzzword.
- **Slow start**: visit groups that talk instead of sticking; announce an event review in
  10 minutes.
- **Single-discussion bottleneck**: unless one person holds the knowledge, split the
  group onto two halves of the board and merge later.
- **Post-it twist** (Brandolini): rotate a badly written event 45°; when asked why,
  restate the event rules. Quality improves on its own.
- **Remote participant via a robot or laptop on a cart**: it failed. Bring people together.
- **Post-it-averse audiences**: alternatives are homework + feedback rounds or a walking
  skeleton team, but you lose the knowledge-transfer side effects.
- Large org: build a **community of practice** (training, wiki, chat channel).
