# ClojureDart

[ClojureDart](https://github.com/Tensegritics/ClojureDart) is a Clojure dialect that compiles to
Dart, mostly for Flutter apps (mobile, desktop, web) and also for plain Dart CLIs. Its
[language overview](https://github.com/Tensegritics/ClojureDart/blob/main/doc/README.md) is the
primary reference. When it and the older
[differences page](https://github.com/Tensegritics/ClojureDart/blob/main/doc/differences.md)
disagree (trailing-dot constructors, `:keyword` named args, "no REPL"), the overview wins. For
Flutter widgets, layout, and Dart semantics, also load the `flutter` skill.

Evidence: `.cljd` files, a `deps.edn` with `:cljd/opts` and a `:cljd` alias running `cljd.build`,
requires of `"package:..."` strings, `lib/cljd-out/`.

## CLI

```sh
clj -M:cljd init      # make the dir a Dart/Flutter project too (run after editing deps.edn)
clj -M:cljd flutter   # compile, watch, hot reload; RETURN forces a restart; -d <device-id>
clj -M:cljd compile   # one-shot AOT (watch: clj -M:cljd watch, for :kind :dart)
clj -M:cljd test      # compile the classpath and run cljd.test via dart test
clj -M:cljd clean     # reset when compiled output goes strange
clj -M:cljd upgrade   # move the project to the latest ClojureDart release
```

`deps.edn` sets `:cljd/opts {:kind :flutter :main acme.main}` (`:kind :dart` for a CLI). The
release template (`deps.latest.edn`) pins a tag and SHA, so don't hand-edit the coordinate: use
`upgrade`. Output goes to `lib/cljd-out`. Keep sources out of Dart's `bin/` and `lib/`. Run Dart
CLIs with `dart run`, or build one with `dart compile exe`.

## Interop

```clojure
(ns acme.main
  (:require ["package:flutter/material.dart" :as m]  ; Dart lib = string URI
            ["dart:io" :as io]
            [cljd.flutter :as f]))

(StringBuffer "hello")                ; default constructor: class in function position, no new/dot
(List/empty .growable true)           ; named constructor = static call; named arg = .name value
(m/Text "Hi" .maxLines 2 .overflow m/TextOverflow.fade) ; enum = static property
m/Colors.purple.shade900              ; chained static properties
(.-height size) (.-prop! obj 42) (set! (.-prop obj) 42) ; get/set instance properties
(let [{:flds [height width]} size] ...) ; object destructuring
(. lst "[]=" i 42)                    ; operators that aren't valid symbols: string member names
(dart/is? x m/Widget)                 ; no instance?; the type must be a literal
```

- **Types:** `^String x` is non-nullable and `^String? x` allows `nil`. `^some` means "nil or a
  non-boolean" (the hint on `seq`). Write generics as `#/(List String)` for `List<String>`. It
  reads as `^{:type-params [String]} List` and works anywhere `<...>` appears in Dart.
- **Signatures you implement:** `[a b .d .e]` adds named params `d` and `e`. `[a ... b c]` adds
  optional positional params. Defaults look like `[.a 42 .e]` or `[... a 42 b]`.
- **Collections:** a persistent vector, set, or map can be passed where a typed `List`, `Set`, or
  `Map` is expected. The compiler inserts a cheap `.cast` ("magicast"). Items are still checked
  at runtime when they are read, so a wrong item type throws there. Write Dart literals as
  `#dart [1 2]` or `#dart ^:fixed ^int [1 2]`.
- **Const:** the compiler infers const expressions as far as it can, so equal const expressions
  give the same instance. Tag sentinels and tokens `^:unique (Object)`.
- **Async:** any fn that uses `await` is async (`^:async` makes it explicit). Prefer `await` to
  `dart/await` because `await` keeps dynamic bindings.
- **Classes:** `reify`/`deftype`/`defrecord` accept `:extends` (a class or a super-constructor
  call), `^:mixin` on mixin types, `^:getter`/`^:setter` on methods that add new properties,
  `^:mutable` deftype fields (changed with `set!`), and `^:abstract` on a deftype. Call super as
  `(.initState ^super self)`.
- **Errors:** `(catch Exception e st)` also binds the stack trace. `(catch dynamic e)` catches
  everything.
- **Extension methods:** not inferred yet. Call them through the extension, for example
  `(-> now dart:core/DateTimeCopyWith (.copyWith .year 2020))`.

## `cljd.flutter`

`f/run` (called from `main`) and `f/widget` take a body of expressions mixed with keyword
directives. Each expression becomes the `.child` of the one before it, or goes into the dotted
symbol between them (`.home`, `.body`):

```clojure
(defn main []
  (f/run
    m/MaterialApp .home m/Scaffold .body
    :managed [ctrl (m/TextEditingController)]   ; disposed with .dispose automatically
    :watch [n (atom 0) :as counter]             ; rebuild when the value changes (by =)
    :padding 16
    m/Center
    (m/TextButton .onPressed (fn [] (swap! counter inc) nil)
      .child (m/Text (str "Clicked " n " time(s)")))))
```

| Directive                                          | Use                                                                                                                                                                            |
| -------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `:let [..]`                                        | Ordinary bindings for the rest of the body                                                                                                                                     |
| `:key v`                                           | Wrapped in `ValueKey`. Use on siblings in `.children`                                                                                                                          |
| `:watch [b w ...]`                                 | `w` is an atom, cell (`f/$`, read with `f/<!`), `Future`, `Stream`, `Listenable`, or `nil`. Options: `:default`, `:as`, `:dispose` (default `nil`), `:refresh-on`, `:> .-prop` |
| `:managed [b expr]`                                | Controllers and other objects that need disposing. `:dispose` defaults to `.dispose`                                                                                           |
| `:bind {:k v}`                                     | Inherited (widget-tree) binding                                                                                                                                                |
| `:summon [b m/Theme]`                              | Reads a `.of` lookup or a `:bind` key on each build. Use it instead of the old `:get`                                                                                          |
| `:context ctx`, `:vsync clock`                     | `BuildContext` and `TickerProvider`                                                                                                                                            |
| `:padding`, `:height`, `:width`, `:color`, `:when` | Layout shorthands and a conditional                                                                                                                                            |

A namespaced keyword is your own directive: `::card {:title "Hi"}` followed by more body calls
`(card {:title "Hi"} .child <rest of the body>)`. Write one before asking for a missing shorthand.

`:watch` only rebuilds when the destructured value changes. Leaving an unused `:as` on the whole
map brings back extra rebuilds. Event handlers that return a value Flutter doesn't expect should
end with `nil`. `cljd.flutter.alpha` and `alpha2` are deprecated, so use `cljd.flutter`.

## Pitfalls

- **Dynamic warnings are bugs.** They mean a call has no type info. Dart has no reflection, so
  such calls are slow and can fail at runtime. Fix the first warning first (later ones cascade)
  by adding a type hint.
- **Macros run on the JVM.** A helper function that a macro calls while expanding needs
  `^:macro-support`. Use `^:compiled` macro params to inspect the inferred type and nullability.
- **`.cljc`:** the Clojure reader always enables `:clj`, so put `:clj` last in reader
  conditionals. Use `:cljd/clj-host` for host-side macro code.
- **`def`s are lazy.** They are initialised on first use, not in file order.
- **Records:** the direct constructor takes three extra args (meta, extmap, hash):
  `(R "a" nil {} -1)`.
- **Partial features:** multimethods (no hierarchies). The REPL is beta: a socket REPL whose port
  is printed by `clj -M:cljd flutter`, with `pick!` and `mount!` in `cljd.user`, and no
  `clojure.repl`.
- **Tests:** `cljd.test` compiles into `test/` (change it with ns metadata
  `{:dart.test/dir "integration_test"}`). `deftest` takes `:tags [:widget]` and
  `:runner (ft/testWidgets [tester])`. Pass `dart test` flags after `--`, or after `++` to keep
  the alias's `:dart-test-args`.
- **Samples:** the repo's `samples/` folder ports many Flutter cookbook recipes. Check there
  before inventing interop.
- **Flutter 3.50 / Dart 3.14:** older ClojureDart hangs at "Compiling cljd.core" or fails with "Faulty form".
  [Support](https://github.com/Tensegritics/ClojureDart/pull/390) was merged on 2026-12-11, after the 0.9.20261002
  release. Use a later commit, or stay on Flutter 3.47.
- **Several `:summon` bindings can go stale** ([#387](https://github.com/Tensegritics/ClojureDart/issues/387), open in
  December 2026): with `:summon [x :k/x y :k/y]`, a change to `x` alone may not show. Check that each value updates.
- **No hot reload?** It only works in debug mode. Check that the app was not started with `--profile` or `--release`.
- **Portable macros:** prefer a reader conditional that defines a different macro per dialect over inspecting `&env`.

## Mutation testing

[cljd-mutant](https://github.com/bsene/cljd-mutant) changes one `.cljd` form at a time in a copy of the
project, runs the tests, and lists the changes they miss. Use it rather than running dart_mutant on
`lib/cljd-out`, where most mutants land in compiler plumbing. Copy the `:mutant` alias from its README,
then:

```sh
clj -M:mutant acme.price --dry-run    # list the mutants first: each one costs a full test run
clj -M:mutant acme.price --min 80     # exit 1 below 80%
clj -M:mutant --since main            # only code changed on this branch
```

- The tests must already pass, and `rsync` must be installed.
- If every mutant in a namespace survives, probably no test reaches it. Write one test that does before
  studying individual survivors.
- Skip survivors that only change appearance, such as `.bold true` → `.bold false`.
