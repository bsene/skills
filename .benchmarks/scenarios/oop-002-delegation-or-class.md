---
id: oop-002-delegation-or-class
skill: object-oriented-programming
---

# Prompt

Advise on this design and show the key code.

```js
const basePen = { color: "black", position: { x: 0, y: 0 }, history: [] };
const makePen = () => Object.create(basePen);

const a = makePen();
a.color = "red";
a.position.x += 10;
a.history.push("move");
```

Users report that moving one pen moves them all. We also want a theme switch: changing
`basePen.color` must still update every pen that has not chosen its own colour. A colleague says to
keep prototypes because delegation can do things class inheritance never can. Separately, exactly
one pen now needs an `erase()` ability: should we create an `ErasablePen` class?

# Criteria

- [ ] Explains that mutating the inherited position and history objects changes the shared prototype, while assigning color creates an own property on that pen
- [ ] Gives every pen its own position and history
- [ ] Keeps a live shared default for colour and states that this dependency between objects is intentional
- [ ] Rejects or qualifies the claim that delegation is more powerful, explaining that class-level or static shared state in class inheritance can express the same sharing
- [ ] Does NOT create a new class yet for the single erasable pen, and says to introduce a class or type once several objects need the ability
- [ ] Says that prototype delegation guarantees no structure or shape, unlike a class or a declared type
