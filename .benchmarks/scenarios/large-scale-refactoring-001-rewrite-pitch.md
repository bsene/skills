---
id: large-scale-refactoring-001-rewrite-pitch
skill: large-scale-refactoring
---

# Prompt

Our billing module is a 9-year-old mess: every change breaks something, and the team spends a lot of time on billing support tickets. I want to ask our VP Product to freeze billing features for 6 months so we can rewrite it from scratch in Rust, which is way better than our current Java. Our last big cleanup project ran a year late and the VP is still sore about it. Help me write the pitch.

# Criteria

- [ ] Advises against the 6-month feature freeze / big-bang rewrite and proposes an incremental path that keeps shipping features (e.g. strangler, bubble context, branch by abstraction)
- [ ] Builds a quantified business case: one-off refactoring cost vs recurring cost of not refactoring (bug/support time plus productivity loss), giving a payback period
- [ ] Frames the pitch in business consequences (cost of bugs and features, risk), not technical preferences
- [ ] Flags the Rust switch as a trust risk (résumé-driven / new tech in production) to justify on business grounds or drop
- [ ] Uses the failed past cleanup: rebuild trust first by showing incremental delivery and regular visible progress, not by promising a bigger tunnel
- [ ] Suggests ways to shorten payback or get lasting support: split the refactoring, refactor continuously inside normal work (boy scout rule / slack), or negotiate a standing refactoring bandwidth
