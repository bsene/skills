# Dart language & Effective Dart

Sources: [Effective Dart](https://dart.dev/effective-dart) and the
[language tour](https://dart.dev/language). Effective Dart labels: **DO** always, **DON'T**
almost never, **PREFER** unless there's a reason, **AVOID** rare exceptions, **CONSIDER**
situational. Most guidelines map to a linter rule (in parentheses).

## Style

- `UpperCamelCase` for types and extensions (`camel_case_types`); `lowercase_with_underscores`
  for packages, directories, files and import prefixes (`file_names`, `library_prefixes`);
  `lowerCamelCase` for everything else, **including constants and enum values**
  (`constant_identifier_names`).
- Acronyms longer than two letters are words: `HttpClient`, `Uri`. Two-letter ones stay caps:
  `ID`, `UI`.
- No `k` prefixes, no leading `_` on non-private names, no `library my_lib;` names.
- Imports: `dart:` → `package:` → relative, each sorted; exports in their own section
  (`directives_ordering`).
- Format with `dart format`; braces on all flow control except a one-line `if` with no `else`.

## Documentation

- `///` doc comments, never `/** */` (`slash_for_doc_comments`). Start with a one-sentence
  summary, then a blank line.
- Side-effect members: third-person verb ("Connects to…"). Booleans: "Whether…". Other
  properties: noun phrase.
- Reference identifiers with `[brackets]`; explain params/returns/throws in prose, not `@param`.
- Doc comment goes before annotations. Document a getter _or_ its setter, not both.

## Usage

- Libraries: never import another package's `lib/src` (`implementation_imports`); never reach
  into or out of `lib/` with relative paths (`avoid_relative_lib_imports`).
- Null: don't initialise to `null` (`avoid_init_to_null`); don't write `== true` on a
  non-nullable `bool`; for `bool?` use `x ?? false`.
- Strings: interpolation over `+`; `$name` not `${name}` for simple identifiers; adjacent
  literals to split long strings.
- Collections: literals (`<int>[]`), `isEmpty` not `length == 0`, `for`-in over
  `forEach((x) {...})`, `toList()` to copy, `whereType<T>()` to filter by type, avoid `cast()`.
- Functions: tear-offs over trivial lambdas (`items.forEach(print)`).
- Members: no getter/setter pair wrapping a plain field; `final` for read-only; `=>` for simple
  members; `this.` only to disambiguate.
- Constructors: initializing formals (`Point(this.x, this.y);`); initializer list instead of
  `late`; no `new`; no redundant `const`.
- Async: `async`/`await` over `.then` chains; don't mark functions `async` for no effect; avoid
  raw `Completer`.

## Design

- Booleans read positively: `isConnected`, `canClose`, `hasElements`. Avoid `getX()` methods;
  use getters. `toX()` returns a copy, `asX()` a live view.
- Prefer top-level functions over classes of only static members, and a function type over a
  one-method abstract class.
- Named parameters for booleans and for anything a caller might skip
  (`avoid_positional_boolean_parameters`).
- Don't return nullable `Future`, `Stream` or collections: return empty ones.
- Return `Future<void>` from async members without a value; avoid `FutureOr<T>` returns.
- Use cascades (`..`) instead of returning `this`.
- Annotate public API types; don't annotate initialised locals; write `dynamic` explicitly if you
  mean it, and avoid it.
- If you override `==`, override `hashCode` (`hash_and_equals`); avoid custom equality on
  mutable classes.

## Null safety

- Types are non-nullable by default; `T?` admits `null`. `required` is independent of
  nullability: `{required int? id}` is legal.
- `?.` short-circuits the rest of the chain; also `?..`, `?[]`. `??` and `??=` for fallbacks.
- `!` is a runtime cast that throws on `null`. Prefer promotion.
- **Promotion** works after `!= null`, `is`, early `return`/`throw`, on locals, parameters and
  **private final fields** (Dart 3.2+). Public or mutable fields don't promote — copy to a local
  or use a pattern:

  ```dart
  if (_user case final user?) greet(user.name);
  ```

- `late` defers the check to runtime; reading an unset `late` throws. `late final x = compute();`
  is a lazy initializer. If you need to ask "is it initialised?", use a nullable field instead.
- `map[key]` returns `V?`.

## Records, patterns, switch

- Records are anonymous, immutable, structurally-equal tuples: `(int, String)`,
  `({double lat, double lng})`. Read with `$1`/`$2` or by name. Use them for multiple returns;
  give long shapes a `typedef`. Use a class when behaviour or identity matters.

  ```dart
  (String, int) parse(String s) => (s.trim(), s.length);
  final (name, length) = parse(input);
  ```

- Patterns destructure and validate in one step — great for JSON:

  ```dart
  if (json case {'user': {'name': String name, 'age': int age}}) {
    return User(name, age);
  }
  throw const FormatException('Unexpected JSON');
  ```

- Object patterns: `case Circle(:final radius)`. Guards: `case (int a, int b) when a > b:`.
  Shared bodies: `Color.red || Color.yellow => true`.
- Switch **expressions** have no fall-through and must be exhaustive; enums and `sealed` types
  are exhaustive without `_`. Switch statements no longer need `break`.

## Class modifiers

| Modifier             | Outside the library you can…         | Use for                                 |
| -------------------- | ------------------------------------ | --------------------------------------- |
| _(none)_             | construct, extend, implement, mix in | rarely, for public API                  |
| `abstract interface` | implement only                       | a pure contract (ports, repositories)   |
| `interface`          | construct, implement; not extend     | concrete class others may fake          |
| `base`               | construct, extend; not implement     | base class whose constructor must run   |
| `final`              | construct only                       | value/model classes, closed API types   |
| `sealed`             | nothing (implicitly abstract)        | closed sum types + exhaustive switching |

Prefer a pure `mixin` or a pure `class` over `mixin class`. Don't extend or implement classes not
designed for it.

## Extensions

- Extension methods (`extension StringX on String { … }`) resolve statically: they don't work on
  `dynamic`. Resolve name clashes with `show`/`hide`, a prefix, or an explicit call.
- Extension types are zero-cost compile-time wrappers for IDs and validated values:

  ```dart
  extension type UserId(String value) {}
  ```

  At runtime they _are_ the representation type (`is`/`as` see through them), so they're not a
  security boundary. Add `implements String` only if every member of the representation should
  be exposed.

## Errors

- `Exception` subtypes for runtime failures a caller can handle; `Error` for programmer bugs.
- Catch with `on` (`avoid_catches_without_on_clauses`), never catch `Error`
  (`avoid_catching_errors`), never swallow silently (`empty_catches`), `rethrow` to keep the
  stack trace.
- In a `try`, write `return await f();` — without `await`, an async error escapes the `catch`.

## Async, streams, isolates

- An `async` function runs synchronously until its first `await`. Put `await` inside
  `try`/`catch`.
- Enable `unawaited_futures` and `discarded_futures`; mark intentional fire-and-forget with
  `unawaited()` from `dart:async`.
- Independent work runs concurrently with `Future.wait([...])` or a record of futures
  `final (a, b) = await (fa, fb).wait;`.
- Streams: `await for` in an `async` function (wrap in `try` — an error ends the loop), or
  `listen()` and **cancel the subscription** (`cancel_subscriptions`). `async*` + `yield` to
  produce one. Prefer `map`/`where`/`asyncMap` over hand-written loops. Single-subscription vs
  broadcast: only broadcast streams accept several listeners.
- Isolates share no memory. `Isolate.run(fn)` for one-off CPU-heavy work (big JSON, image
  processing); errors propagate to the caller. In Flutter use `compute`. Flutter web has no
  multiple isolates. Long-lived workers: `Isolate.spawn` + `ReceivePort`/`SendPort`.
