---
id: event-storming-001-claims-kickoff
skill: event-storming
---

# Prompt

We're starting a new B2B insurance claims platform to replace our 15-year-old claims system. The CTO's plan: three weeks of architecture meetings where our four architects write a target-architecture document, then the dev teams implement it. A developer suggested Event Storming instead. Our idea: book a room for one afternoon with the architects and tech leads, put the old system's database tables and services on the wall, and work out the new architecture from there. The claim handlers at our client insurers are the real users, but they can't attend. How should we run this?

# Criteria

- [ ] Replaces the multi-week document-driven design with a short Big Picture Event Storming, a rough shared design up front, then incremental design
- [ ] Puts domain experts in the room (roughly half domain experts, half technical people), not only architects and tech leads
- [ ] Says not to model the legacy system (tables/services); model the domain as if starting from scratch and treat the migration path separately
- [ ] Proposes role-playing: in-house experts take on the absent client roles (e.g. claim handler)
- [ ] Gives an agenda with event generation, chronological sorting, actors/external systems and storytelling (including reverse storytelling), with domain events written in past tense in business language
- [ ] Proposes architecture follow-ups on the board: bounded contexts, then classifying them core / supporting / generic (build vs buy)
- [ ] Ends the workshop with next actions and owners drawn from the parked problems/hotspots, and warns against cramming it into one afternoon (e.g. 2-hour blocks over days with breaks)
