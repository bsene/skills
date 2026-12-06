# Codebase design for agents

Source: [AI Hero](https://www.aihero.dev/), building on Ousterhout's _A Philosophy of
Software Design_ and Feathers' seams.

## Why

Agents see a flat web of importable modules, not your mental map. Shallow, tangled
modules cost three ways: slow feedback, hard navigation, and the human burning out
holding it all together. Match the file system to the mental map: 7–8 deep modules
you reason about, internals delegated to the agent, tests locking behaviour.

## Vocabulary (use these words, not the loose ones)

| Term          | Meaning                                                                                               | Instead of               |
| ------------- | ----------------------------------------------------------------------------------------------------- | ------------------------ |
| **Module**    | Anything with an interface and an implementation, any scale                                           | unit, component, service |
| **Interface** | All a caller must know: signature + invariants, ordering, error modes, config, performance            | API, signature           |
| **Depth**     | Behaviour a caller/test can exercise per unit of interface learned (deep = much behind little)        | lines-of-code ratio      |
| **Seam**      | A place to alter behaviour without editing there; the _location_ of an interface                      | boundary                 |
| **Adapter**   | Concrete thing satisfying an interface at a seam (in-memory fake and Postgres repo are both adapters) | —                        |
| **Leverage**  | What callers gain from depth                                                                          | —                        |
| **Locality**  | What maintainers gain: change, bugs, verification stay in one place                                   | —                        |

## Principles

- Depth belongs to the interface. Internals may be many small parts; callers never see them.
- **Deletion test**: delete the module in thought. Complexity vanishes → it was a
  pass-through. Complexity reappears in N callers → it was earning its keep.
- **The interface is the test surface.** Needing to test past it = wrong shape.
- **One adapter = hypothetical seam; two = real seam.** Don't cut a seam until something varies.
- One folder per module, exports only through its public interface: progressive
  disclosure for the agent.
- Design it twice: generate 3+ radically different interfaces, compare on depth,
  locality, seam placement.

## Finding deepening candidates

Focus on files that change often (recent history), not dormant code. Look for:
pure functions extracted only for testability while bugs live in callers; modules
leaking across seams; a concept that needs five files open to understand. Rate each
candidate Strong / Worth exploring / Speculative, grill the chosen one, then route
the decision through spec → tickets → implement. Survey changes no code. Record a
rejected candidate as an ADR so it isn't proposed again. Best prompt before a big
build: "how can we make this change easy?"
