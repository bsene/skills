---
name: lisper
description: Write, review, debug, and configure Lisp-family code, including Common Lisp, Scheme, CHICKEN Scheme, Racket, JVM Clojure, ClojureScript, ClojureDart, Emacs Lisp, Hy, Fennel, and Janet. Use for R7RS/R6RS libraries (.scm, .sld, .sls), SRFIs, CHICKEN eggs, csi/csc, Scheme-to-C compilation and FFI, .clj/.cljc/.cljs/.cljd files, deps.edn, Leiningen, shadow-cljs, ClojureDart Flutter apps (cljd.flutter, clj -M:cljd), JVM/JS/Dart interop, Clojure heap dumps and memory leaks, CLJS compiler configuration and async code, Clojure/CLJS monoids and partitioned aggregation, unspecified Lisp tasks, dialect comparisons, and ports between Lisps. Distinguish Babashka/nbb scripts from JVM Clojure and compiled CLJS.
---

# Lisper

Identify the dialect and implementation before applying Lisp idioms. Shared parentheses do not imply shared evaluation rules, libraries, or tooling. Read only the specialist guidance needed for the task.

## Identify and route

Inspect source headers, imports, project manifests, and the documented run command. A `.lisp` or `.scm` extension alone does not establish the implementation. Ask which runtime is intended when the available evidence cannot resolve a consequential choice.

| Dialect or runtime           | Evidence to inspect                                                                      | Guidance to load                                                                                                                                                                                        |
| ---------------------------- | ---------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| JVM Clojure / ClojureScript  | `.clj`, `.cljs`, `.cljc`, `deps.edn`, `project.clj`, `shadow-cljs.edn`                   | [Clojure & ClojureScript guidance](references/clojure.md); for promises or async code, also read [Async functions](references/async-functions.md)                                                       |
| ClojureDart                  | `.cljd`, `deps.edn` with `:cljd/opts`, `"package:..."` requires                          | [ClojureDart guidance](references/clojuredart.md); for Flutter widgets and Dart semantics also load the `flutter` skill                                                                                 |
| Babashka / nbb               | `bb.edn`, `nbb.edn`, script shebang or invocation                                        | [Babashka guidance](references/babashka.md) or [nbb documentation](https://github.com/babashka/nbb); check interpreter support before assuming JVM or compiled CLJS APIs                                |
| Squint / Cherry              | `squint.edn`, `squint-cljs` or `cherry-cljs` in `package.json`                           | [Squint](https://github.com/squint-cljs/squint): CLJS syntax over mutable JS objects and arrays, keywords are strings. [Cherry](https://github.com/squint-cljs/cherry) keeps CLJS data structures       |
| ClojureNative (was jank)     | `.cljn` or older `.jank`, `cljn` or `jank` binary, `:cljn` or `:jank` reader conditional | [ClojureNative](https://jank-lang.org/): Clojure on C++. The [rename](https://jank-lang.org/blog/2026-12-11-clojurenative) from jank is in progress, so check which names the installed version accepts |
| Jolt                         | `jolt` command or shebang                                                                | [Jolt](https://github.com/jolt-lang/jolt): Clojure on Chez Scheme; check its library list before assuming a JVM library works                                                                           |
| Phel                         | `.phel`, `phel-lang/phel-lang` in `composer.json`                                        | [Phel documentation](https://phel-lang.org/): Clojure-like, compiles to PHP; keep PHP runtime constraints                                                                                               |
| CHICKEN Scheme               | CHICKEN imports, eggs, `csi`, `csc`, `chicken-install`                                   | [CHICKEN Scheme guidance](references/chicken-scheme.md)                                                                                                                                                 |
| Other / portable Scheme code | `.sld`, `.sls`, `define-library`, `(import (scheme base))`, `(import (rnrs))`            | [Scheme guidance](references/scheme.md), then the implementation's manual                                                                                                                               |
| Racket                       | `.rkt`, `#lang`, `info.rkt`                                                              | [Racket Guide](https://docs.racket-lang.org/guide/); honor the actual `#lang`, including teaching and typed languages                                                                                   |
| Common Lisp                  | `.lisp`, `.cl`, `.asd`, `defpackage`, `in-package`, implementation invocation            | [Common Lisp guidance](#common-lisp)                                                                                                                                                                    |
| Emacs Lisp                   | `.el`, file-local variables, `require`, `provide`                                        | [Emacs Lisp manual](https://www.gnu.org/software/emacs/manual/html_node/elisp/); inspect lexical binding and the supported Emacs version                                                                |
| Hy                           | `.hy`, Python project configuration                                                      | [Hy documentation](https://hylang.org/); preserve Python runtime and interop constraints                                                                                                                |
| Fennel                       | `.fnl`, Lua host configuration                                                           | [Fennel reference](https://fennel-lang.org/reference); preserve Lua host constraints                                                                                                                    |
| Janet                        | `.janet`, project run command                                                            | [Janet documentation](https://janet-lang.org/); use Janet's own collection and runtime semantics                                                                                                        |

For another Lisp dialect, identify its implementation and consult its language manual before proposing dialect-specific code. Do not silently substitute Common Lisp or Scheme.

For Clojure/ClojureScript aggregation, merging, `reduce`/`fold`, empty collections, or partitioned/parallel summaries, read [Monoids](references/monoids.md). Check associativity and a natural identity before using partitioned reduction; prefer core functions over a new abstraction.

For `OutOfMemoryError`, memory leaks, or reading a JVM Clojure heap dump, read [Clojure heap dumps](references/jvm-heap-dumps.md). For slow protocol dispatch or protocol extension surprises, read [Protocols](references/clojure-idioms-and-performance.md#protocols).

For required map keys, `:keys!`, `:select`/`:excess`/`:missing`, `selector`, or passing data through without breaking on unknown keys, read [Checked keys and selection](references/checked-keys-and-selection.md) (Clojure 1.13, alpha in December 2026).

## Common Lisp

Use the [Common Lisp HyperSpec](https://www.lispworks.com/documentation/HyperSpec/Front/index.htm) for standard behavior and the implementation manual for extensions, compiler options, and deployment; for SBCL, use its [manual](https://www.sbcl.org/manual/).

- Preserve existing ASDF systems, packages, dependencies, and test conventions. A Lisp package manages symbol names; it is not a dependency installer.
- Respect separate function and value namespaces: use `funcall` for a function held in a variable and `#'` for a function reference.
- Use `let` for parallel bindings, `let*` for sequential bindings, `flet` for local functions, and `labels` when local functions need recursive bindings.
- `nil` is both false and the empty list; every other value is true. Preserve multiple values where callers expect them.
- Preserve condition and restart behavior. Use `unwind-protect` or resource macros such as `with-open-file` for cleanup.
- Prefer ordinary functions until evaluation control requires a macro. Inspect expansions and prevent accidental variable capture or repeated argument evaluation.
- Do not rely on portable tail-call elimination. Use an iteration construct for unbounded work unless the target implementation guarantees the required behavior.

## Work across dialects

- Confirm reader syntax, quoting, evaluation order, truthiness, equality, scoping, mutation, and numeric behavior when porting. Translate intent rather than replacing function names mechanically.
- Use the project's REPL for small experiments when available, then retain the result in source. Account for stale definitions; a working interactive image does not prove a clean process can load the project.
- Check macro expansion with the dialect's tools. Common Lisp macros, Scheme hygienic macros, and Clojure macros have different binding and expansion rules.
- Keep input validation and error handling when porting code. Never use `eval` to parse untrusted data; check reader safety separately, since reading may itself execute code in some dialects.
- Report the dialect, implementation, and checks actually performed. Separate portable language behavior from implementation-specific assumptions.

## Book-derived guidance

Read only the relevant section of [Lisp programming from the bookshelf](references/book-derived-guidance.md) when the task involves:

- Recursive lists or trees: base cases, progress, accumulators, and teaching-language assumptions from _The Little Schemer_ and _SICP_.
- Common Lisp collections: equality, shared structure, destructive operations, and representation choices from _ANSI Common Lisp_.
- Common Lisp macros: functions versus macros, variable capture, evaluation count/order, and expansion-time effects from _On Lisp_.
- State, delayed evaluation, or interpreters: environment models and abstraction boundaries from _SICP_.
- Portable Scheme: truthiness, operand order, proper tail calls, and hygienic macros checked against R7RS-small.
- Clojure laziness, concurrency primitives, transients/performance, and macro hygiene: [Clojure idioms and performance](references/clojure-idioms-and-performance.md), from _The Joy of Clojure_ and _Living Clojure_.

## Benchmark

Run 2026-12-24 (both Scheme rows: 2026-12-27) with `deepseek/deepseek-v4.1-flash-1214`, 3 runs per condition, graded by Claude Sonnet. Mean share of criteria met:

| Scenario (`.benchmarks/scenarios/`)     | Without | With | Delta |
| --------------------------------------- | ------- | ---- | ----- |
| `scheme-001-r6rs-to-r7rs-port`          | 83%     | 100% | +17%  |
| `babashka-001-ship-cli`                 | 67%     | 100% | +33%  |
| `clojuredart-001-upgrade-and-stale-ui`  | 73%     | 93%  | +20%  |
| `clojure-001-async-await`               | 89%     | 100% | +11%  |
| `monoids-001-parallel-merge`            | 89%     | 100% | +11%  |
| `clojure-002-jvm-traps`                 | 100%    | 100% | +0%   |
| `chicken-scheme-001-chicken5-migration` | 100%    | 100% | +0%   |
| `clojure-003-heap-dump`                 | 60%     | 100% | +40%  |
| `clojure-004-protocol-traps`            | 100%    | 100% | +0%   |

The `clojure-003` and `clojure-004` rows were run on 2026-12-30 with the same model and run count, graded by Claude Sonnet 5.6, not blind. `clojure-002` was rerun then and stayed at 100% both ways.

> **PASS**. In the Scheme port, all three answers with the skill ran on MIT Scheme 12.1 and CHICKEN 6.1; none without it did, because the commands did not load the library or asked for a missing `r7rs` module. The Babashka score was 83% before the page explained why processes fail in a shutdown hook. Older per-model results are in the matching reference files.
