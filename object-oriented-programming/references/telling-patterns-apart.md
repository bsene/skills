# Telling Patterns Apart

Many GoF patterns are "an object that holds another object". Identify them by intent and by two
structural questions: does the wrapper keep the same interface, and how many objects does it
hold? For creation patterns, Strategy code, and TypeScript decorators see
[patterns.md](patterns.md).

## Wrappers and indirection

| Pattern       | Interface seen by the client          | Holds                               | Intent                                          |
| ------------- | ------------------------------------- | ----------------------------------- | ----------------------------------------------- |
| **Adapter**   | Changed to the one the client expects | One incompatible object             | Make an existing object fit; behavior unchanged |
| **Facade**    | New and simpler                       | A whole subsystem                   | Hide complicated collaboration; no polymorphism |
| **Proxy**     | Same                                  | One real subject                    | Control access: lazy load, cache, permission    |
| **Decorator** | Same                                  | One component                       | Add behavior; stack in any combination          |
| **Composite** | Same                                  | Many components                     | Treat a tree and a leaf the same way            |
| **Bridge**    | Two separate hierarchies              | One object from the other hierarchy | Let two dimensions vary independently           |

Close calls:

- **Decorator vs Composite**: one child gives a chain; many children give a tree.
- **Decorator vs Proxy**: near-identical structure. Stackable optional behavior is a decorator; a
  gatekeeper deciding whether or when to delegate is a proxy.
- **Adapter vs Facade**: an adapter targets an interface that already exists; a facade invents a
  simpler one.
- **Decorator vs Bridge**: a decorator combines any subset of _one_ set of behaviors; a bridge
  pairs one item from _each of two_ sets. Trigger for a bridge: class names that multiply, such
  as `LongArtistView`, `ShortArtistView`, `LongBookView`.
- **Decorator order matters**: "add 10 then double" is not "double then add 10". Test the order
  you ship.

## Behavior held as an object

| Pattern         | Recognise it by                                  | Use when                                            |
| --------------- | ------------------------------------------------ | --------------------------------------------------- |
| **Strategy**    | Context is given an algorithm and calls it       | Caller chooses how something is done                |
| **State**       | The held object is replaced as events arrive     | The same call behaves differently per mode          |
| **Command**     | An action is stored, queued, logged, or undone   | You need the action as a value, not just a call     |
| **Null Object** | An implementation that deliberately does nothing | Absence is a normal case and callers check for null |

- **State**: before writing classes, fill in the full state × event table. The empty cells are the
  bugs ("pay while already open", "enter while closed"). In TypeScript a small machine is often
  clearer as a discriminated union.
- **Command**: whoever triggers the command receives it, never builds it. Undo needs each command
  to know its inverse or keep the previous state. If nothing stores the action, use a function.
- **Null Object**: use it for "nothing to do", never to hide a failure or missing required data. A
  payment gateway that silently does nothing is a bug.

## Worked example: patterns that emerge

Here Composite, Decorator, and Null Object share one small interface. None was planned; each
answers a concrete need.

```ts
type Battle = { hp: number; poisoned: number };

interface Effect {
  apply(battle: Battle): void;
}

class Damage implements Effect {
  constructor(private readonly amount: number) {}
  apply(battle: Battle) {
    battle.hp -= this.amount;
  }
}

class Poison implements Effect {
  constructor(private readonly rounds: number) {}
  apply(battle: Battle) {
    battle.poisoned = this.rounds;
  }
}

// Null Object: "no else branch" without null checks
const noEffect: Effect = { apply() {} };

// Composite: many children, still an Effect
class Sequence implements Effect {
  constructor(private readonly effects: readonly Effect[]) {}
  apply(battle: Battle) {
    for (const effect of this.effects) effect.apply(battle);
  }
}

class When implements Effect {
  constructor(
    private readonly test: (battle: Battle) => boolean,
    private readonly then: Effect,
    private readonly otherwise: Effect = noEffect,
  ) {}
  apply(battle: Battle) {
    (this.test(battle) ? this.then : this.otherwise).apply(battle);
  }
}

// Decorator: one child, same interface, added behavior
class Logged implements Effect {
  constructor(
    private readonly inner: Effect,
    private readonly log: (line: string) => void,
  ) {}
  apply(battle: Battle) {
    const before = battle.hp;
    this.inner.apply(battle);
    this.log(`hp ${before} -> ${battle.hp}`);
  }
}

const bite = new Sequence([
  new Damage(20),
  new When((b) => b.hp < 50, new Poison(3)),
]);

const battle: Battle = { hp: 60, poisoned: 0 };
new Logged(bite, console.log).apply(battle); // hp 60 -> 40
console.log(battle.poisoned); // 3
```

`Effect` has one method, so plain functions `(battle: Battle) => void` also work and are shorter.
Keep the objects when effects need names, inspection, serialization, or a second operation such
as `describe()`.

## In review

Name a pattern only when it explains a problem visible in the code. Start from the need (a growing
conditional, multiplying classes, repeated null checks), not from the catalog.

## Sources

Christopher Okhravi:
[Structural Patterns comparison](https://www.youtube.com/watch?v=lPsSL6_7NBg),
[Composite vs Decorator](https://www.youtube.com/watch?v=EECfgFQ44Kg),
[State](https://www.youtube.com/watch?v=N12L5D78MAA),
[Accidentally Used Design Patterns When Rebuilding Pokémon](https://www.youtube.com/watch?v=f_0TFCNvCC4),
and his [Bridge and Null Object episodes](https://www.youtube.com/@ChristopherOkhravi/videos).
The function, union, and Null Object cautions are this skill's own guidance.
