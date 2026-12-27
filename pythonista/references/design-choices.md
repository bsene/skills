# Design Choices

When a Python feature helps and when it hides something. Distilled from [ArjanCodes](https://www.youtube.com/@ArjanCodes) videos (2025-2026), linked per section; the limits and corrections are this skill's own.

## Features that get overused

From [7 Python features that make your code worse](https://www.youtube.com/watch?v=RHCyTWaRZSk) and [Stop using properties like this](https://www.youtube.com/watch?v=wHLZ_uTrCYA).

| Feature           | Good for                            | Switch when                                                                                             |
| ----------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `@property`       | Cheap, deterministic, derived state | It does I/O, can fail, is slow, or needs `await`: use a method. A setter may validate, never save       |
| `@dataclass`      | Config, events, value objects       | The object owns rules (a discount capped at 100%): use a class whose methods enforce them               |
| `match`           | Matching on structure               | You test one flag: use `if`                                                                             |
| `functools.cache` | Pure functions of their arguments   | The answer changes over time: it never expires. Use a cache with a size and TTL (`cachetools.TTLCache`) |
| Decorators        | Independent cross-cutting concerns  | Order matters to the business (permission, retry, transaction, audit): write the flow in the body       |
| `async`           | I/O at the edge                     | It spreads into rules: fetch first, then pass plain data to a sync function                             |
| `slots=True`      | Many small stable objects           | Callers attach attributes, or need `weakref` (add `weakref_slot=True`)                                  |

Stacked decorators run top to bottom. `@retry` above `@transactional` retries the whole transaction; make sure the operation is idempotent first.

## Stop `None` at the edge

From [Stop checking for None everywhere](https://www.youtube.com/watch?v=h8ZwhU3PpVw). Raw input may have gaps; the core should not. Pick the first that fits:

1. **A real default**: `field(default_factory=list)` instead of `list | None`, when empty and missing mean the same thing.
2. **Convert once**: `prepare(raw: Telemetry) -> ReadyDrone` raises if a field is missing. Core functions accept only `ReadyDrone`.
3. **Raise instead of returning `None`** when the function could not do its job.
4. **One type per state** (`OfflineDrone`, `ReadyDrone`) instead of one class with many optional fields.
5. **A do-nothing object** for an optional collaborator such as a logger. Never to hide a failure.
6. **A sentinel** when `None` is a valid value and "not given" must differ.

`None` is still right for a lookup where absence is a normal answer. Result types work, but most Python callers expect exceptions.

## Value objects for rules on a value

From [Make invalid states impossible](https://www.youtube.com/watch?v=CWYwz3iV1g0). Validate once, at construction, and let the signature say what is expected:

```python
from dataclasses import dataclass
from decimal import Decimal


@dataclass(frozen=True, slots=True)
class Percentage:
    value: Decimal  # 0 to 1

    def __post_init__(self) -> None:
        if not 0 <= self.value <= 1:
            raise ValueError(f"percentage must be between 0 and 1, got {self.value}")

    @classmethod
    def from_percent(cls, percent: int) -> "Percentage":
        return cls(Decimal(percent) / 100)
```

- Use `Decimal` or integer cents for money. The video uses `float` to keep the example short.
- Subclassing `float` avoids `.value`, but arithmetic returns a plain `float` and the guarantee is gone.
- An enum answers "which option?"; a value object answers "is this valid?".

## Flags that keep multiplying

From [Use policies instead of boolean flags](https://www.youtube.com/watch?v=wYeDGkdMi3g). When rules pile up in one function, make each rule a function with the same signature and run a list of them:

```python
type Policy = Callable[[User, Request], Request]


def apply_policies(user: User, request: Request, policies: Iterable[Policy]) -> Request:
    for policy in policies:
        request = policy(user, request)
    return request
```

- Strategy picks one algorithm; policies combine several rules.
- Two or three stable conditions are clearer as `if` statements.
- The video enables policies from an environment variable. Do not do that for security checks: a typo or a missing value would remove authentication. Keep those in code and fail closed.

## Third-party APIs behind your own types

From [How to stop third-party APIs from ruining your code](https://www.youtube.com/watch?v=vskwNNdnqMc). A wrapper that returns the vendor's object or lets its exceptions through has simplified calls without removing the coupling. Four things must not cross: **operations, data types, errors and vocabulary**.

- Define a `Protocol` with your own verbs (`pay`, `refund`) and your own result type. One module imports the vendor SDK.
- Catch the vendor's exceptions in that module and raise your own (`PaymentDeclined ... from err`), or return them in the result.
- Tests then use a small fake instead of patching the SDK.
- Avoid the pass-through wrapper (`create_payment_intent`), the wrapper that does everything, and hiding what callers must know (payment is pending, customer must authenticate).

## Dataclass, Pydantic or ORM model

From [Why dataclasses disappear in real applications](https://www.youtube.com/watch?v=NRIgLNzmnYY). Frameworks bring their own models, so do not force a dataclass into them. Do keep separate types for separate jobs: what a client may send (no `id`), what you store, and what you return.

## Small is not the goal

From [Why "clean code" often creates worse designs](https://www.youtube.com/watch?v=U4sPMwAiXco). Containers, protocols and short methods can wrap an untouched mess. Before splitting, ask what changes together:

1. Remove a layer that has one implementation and hides nothing.
2. Turn a class with one method into a function, and its settings into a frozen config object.
3. Make the pipeline visible in `main`: `load`, `summarize`, `export`. The caller chooses the exporter; do not pass a flag down for it.
