# Modularity, Bounded Contexts and the Modular Monolith

Distilled from LinkedIn posts (2025-2026) by `meveillard` (software craft coach).

## Modularity first

- Quality is a slider, not a switch. Tests can be added later (at a higher cost), a
  framework swap is routine once tests and architecture exist, and local architecture
  can be refactored. **Breaking modularity at large scale is what you cannot undo.**
- A well-modularised but poorly tested codebase beats a well-tested but poorly
  modularised one: good modules contain the damage of a bad module (no tests, old
  tech, debt) and let teams work in parallel.
- Cost order of magnitude: a modularity study at t0 (interview business people, map
  functional modules / contexts, a few iterations, on paper) ≈ €10-20K. Discovering
  it after years ≈ 10-100x more, often a rewrite. Use this in a business case.
- Badly modularised code pushes tests to the top (end-to-end), since nothing smaller
  can be isolated.

## Finding bounded contexts

- A bounded context is a zone where each term has **one meaning** (Evans). First
  approximation: a functional module.
- Split by **business purpose and verb**, not by entity or technical layer.
  - Not by layer ("application", "database"): they serve the same purpose and talk
    constantly.
  - Not by entity ("invoices"): issuing an invoice (_billing_: customer, products,
    VAT, contract terms, core to the business) and collecting it once overdue
    (_collection_: amount and delay only, often a third-party tool) are two contexts
    for the same invoice.
  - "Model a table" has no answer without "what for?" (surgery, dining, poker).
- Chatty contexts mean a responsibility is in the wrong place, or the two are one
  context. Modularity reduces large-scale exchanges; it never removes them.

## Modular monolith

Bounded contexts from real strategic DDD work, shipped in one deployable. Redeploying
one context redeploys all; it keeps the door open to microservices.

1. Isolate the domain inside each context (hexagonal or functional core / imperative
   shell), even though the HTTP API and infrastructure are shared.
2. Share a database engine when contexts need the same kind, but mirror the contexts
   in it: **one schema per context**.
3. **No context reads or writes a neighbour's schema.** Call its API (tell, don't ask).
4. Consider calling the real HTTP API rather than in-memory functions: it crosses
   validation, eases a later split, balances across instances, at the cost of latency.
5. Prefer events over direct calls (choreography): each context records what it will
   need, works when others are down, and only calls stateless services (PDF, email).
   Distributed transactions and rollback become the hard part.

## Hexagonal architecture and ORMs

An ORM exposes entities mapped onto tables and decides when to read and write; that
is the opposite of a domain that depends on nothing. Using the ORM only to implement a
secondary port works, but you keep the hexagon's benefits and lose the ORM's. An ORM
fits CRUD; once real business rules sit in a hexagon, map to plain domain objects and
write the SQL (the ORM's promise holds for the simple 80% anyway).

## CQRS is not Event Sourcing

- **CQRS**: separate write and read models when reads and writes are asymmetric in
  nature or scale. Example: store each submitted number (audit proof) and keep a read
  model `{count, sum}` for the average.
- **Event Sourcing**: append-only facts inside one context. It pairs well with CQRS as
  the write model.
- CQRS adds model-synchronisation complexity: use it only when the original problem is
  real and pressing.

### When not to event-source

Decide **per module**, never for the whole system
([Dudycz](https://www.architecture-weekly.com/p/when-not-to-use-event-sourcing)).

- **Poor fit:** a bag of data that is only stored, listed and edited (content, dictionaries,
  configuration). First ask where it is heading: templates, approvals and hand-offs turn a
  form into a workflow, which is a good fit.
- **Team before domain:** if the current approach works, keep it; CRUD done well beats event
  sourcing done badly. If only one person knows the pattern and cannot train the others, do
  not start, even when the domain fits.
- **Start small:** one simple, low-risk feature with an audit or diagnostics need. Learn from
  it, then extend. The same goes for any pattern new to the team.

## Coupling across services

Events invert the dependency and remove temporal coupling; they don't remove coupling
([Your Event-Driven Architecture Is STILL Tightly Coupled](https://www.youtube.com/watch?v=1G38wJ0KWSY)).

- **Semantic coupling:** consumers depend on what an event _means_ and _when_ it fires.
  Moving `ShipmentArrived` from "at the gate" to "entered the geofence" breaks billing with
  no schema change. Changing meaning is a breaking change: publish a new event.
- **Internal is not external.** Granular events are a module's implementation detail. If
  others rebuild a total from `ItemAdded`, they will forget `ItemRemoved`. Publish a separate
  **summary event** carrying the business fact and what consumers need, computed by the module
  that owns the rule, on its own channel
  ([Dudycz](https://www.architecture-weekly.com/p/internal-and-external-events-or-how)).
  - Treat it as an API: ask for the consumer's scenario first, whether they need a copy of the
    data or a trigger, and whether it holds personal data.
  - Enrich from the state **as of that event**; loading current state may already include a
    later change.
  - One consumer that must act and answer back? That is a command, not an event.
- **Schema and behavioral coupling** remain too: version contracts, and don't let consumers
  rely on ordering or side effects the publisher never promised.
- **Generate identity before persisting**
  ([Stop Letting Your Database Generate IDs](https://www.youtube.com/watch?v=4WGaPdIS_G0)).
  The client (or the API) creates the UUID and sends it with the command, so async
  processing needs no placeholder record, the client can poll status by that ID, and every
  context correlates its events on it. Each context keeps its own view of the entity; prefer
  that over fat events that copy all its data around.

## Buy reversibility before prediction

Scale brings many states, interdependencies, uncertainty and irreversibility. In software
the last is usually the cheapest to attack
([Beck](https://newsletter.kentbeck.com/p/taming-complexity-with-reversibility)):

- Slice one big decision into several that can be undone: feature flags, staged rollout,
  frequent deployment.
- Change storage reversibly: write to old and new, backfill, read both and compare, then
  switch.
- Sort decisions early. Those touching privacy, trust or money are not reversible and need
  up-front analysis; the others need a quick trial and a way back.
- To find the next investment, list decisions you regret and ask what would have revealed
  or reversed them sooner.

## Library vs framework

The difference is **inversion of control**, not size: you call a library; a framework
calls you (React: library; Jest, Express: frameworks). Frameworks guide less
experienced teams to a robust result fast; experienced teams end up patching around
their limits.

## Walking skeleton

A tiny end-to-end function whose real purpose is to link the main architectural
components (Cockburn); architecture and features then evolve in parallel. Settle early:
architecture, authentication and authorisation, security practices, naming and style
conventions, test practices, CI/CD, production logs, design system. Record each choice
in an ADR so it is not reopened while the context is unchanged.

## POC vs MVP

- **POC**: validates a market or a technical approach. Weeks at most, quick and dirty
  on purpose (mock-ups or vibe coding are fine). **Thrown away**, never built upon.
- **MVP**: acquires users, so it is in production: little scope, done well (security,
  errors, logs, backups, monitoring), built on a walking skeleton. Months with a team.
- Ask "what are we building?" before choosing the quality level.
