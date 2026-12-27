---
id: testing-002-simulation-and-explosion
skill: testing
---

# Prompt

We have two testing problems. How should we fix them?

1. `Warehouse.restock()` calls `Aisle.restock()`, which calls `Shelf.restock()`. We test everything through `Warehouse` with real objects. Shelf has 5 distinct cases, Aisle 4 and Warehouse 3. The suite keeps growing, we still miss bugs, and the classes are getting harder to test alone. One developer wants to replace every collaborator with mocks.

2. We simulate customers moving through a shop: thousands of agents with simple local rules. Nobody can say in advance what the final state should be, so the only test is a snapshot of the final state that we regenerate whenever it changes.

# Criteria

- [ ] Explains that covering combinations from the top multiplies (about 5 x 4 x 3 = 60) while testing each level's own cases adds (about 12)
- [ ] Puts edge cases at the level that owns the rule and keeps only a few broad tests for wiring
- [ ] Links the difficulty of testing classes alone to coupling, which the top-level tests let through without feedback
- [ ] Does not accept mocking everything: says mocks can pass while the real parts do not fit, and gives a way to check the fit (contract tests on fake and real, or real collaborators)
- [ ] For the simulation, tests individual rules or interactions with known expected values
- [ ] For the simulation, asserts invariants or properties of the whole run, and controls randomness with a fixed seed or equivalent
- [ ] Says why the regenerated snapshot is weak evidence: it records whatever the code did rather than what is correct
