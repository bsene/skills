# Modern OCaml

Detail for [OCaml](../SKILL.md). How to write OCaml today, what each feature requires, and what to stop doing. Sources: the [official manual](https://ocaml.org/manual/latest/index.html), the [releases](https://ocaml.org/releases), and the [Dune documentation](https://dune.readthedocs.io/en/stable/).

## Habits

| Instead of                                                | Do                                                                                           | Since     |
| --------------------------------------------------------- | -------------------------------------------------------------------------------------------- | --------- |
| Nested `match` on `result` or `option`                    | `let*` from `Result.Syntax` / `Option.Syntax`                                                | 5.4 / 5.5 |
| `Str`, or a hand-written loop, to search or split strings | `String.includes`, `String.split_first`, `String.replace_all`                                | 5.5       |
| `open_in`, a read loop, `close_in`                        | `In_channel.with_open_text path In_channel.input_all`                                        | 4.14      |
| A resizable array built by hand                           | `Dynarray`                                                                                   | 5.2       |
| An `(int * int)` whose order you must remember            | A labelled tuple `(~min, ~max)`, or a record if it is used widely                            | 5.4       |
| An array that nobody should modify                        | `'a iarray`                                                                                  | 5.4       |
| An accumulator and `List.rev` to avoid a stack overflow   | `[@tail_mod_cons]`                                                                           | 4.14      |
| A `ref` shared between domains                            | `Atomic`, or one result per domain; see [concurrency](concurrency-and-parallelism.md)        | 5.0       |
| Callback or monad plumbing for new I/O code               | Direct style with Eio; keep Lwt where it is already used                                     | 5.x       |
| One global opam switch for everything                     | Dependencies per project, locked: [Dune package management or a local switch](#dependencies) |           |

## Choosing versions

- **New project:** newest stable OCaml with its latest patch release, since patches carry security and miscompilation fixes. Look it up, because your memory is older than the releases: `opam update`, then `opam show ocaml-base-compiler -f all-versions` (ignore `~alpha`, `~beta`, `~rc`), or [ocaml.org/releases](https://ocaml.org/releases). If you cannot check, say so and give the command.
- **Existing project:** the `ocaml` bound in `dune-project` decides. Do not use a feature newer than the lower bound, and do not raise the bound without asking.
- **`(lang dune X.Y)`** turns behaviour on; it is not the installed version. `dune init proj` writes the right one.
- **Library:** set the lower bound to the newest feature you really use, and test that version in CI. OCaml 4.14 has no domains or effects.

## New syntax

| Since | Feature                                                                                    |
| ----- | ------------------------------------------------------------------------------------------ |
| 5.3   | `effect` patterns in `match`/`try`; see [concurrency](concurrency-and-parallelism.md)      |
| 5.4   | Labelled tuples `(~x, ~y)`, immutable arrays `'a iarray`, atomic record fields `[@atomic]` |
| 5.5   | Polymorphic parameters, module-dependent functions, `let type … in`, external types        |

```ocaml
(* 5.4: labelled tuples, for returning two values of the same type *)
let min_max xs =
  (~min:(List.fold_left min max_int xs), ~max:(List.fold_left max min_int xs))

let range xs =
  let ~min, ~max = min_max xs in
  max - min

(* 5.4: the annotation makes [| … |] an immutable array *)
let primes : int iarray = [| 2; 3; 5; 7 |]
let first = Iarray.get primes 0

(* 5.5: a function argument that stays polymorphic *)
let sizes (length : 'a. 'a list -> int) ints strings = (length ints, length strings)

(* 5.5: a first-class module whose type later arguments depend on *)
let sort_with (module O : Set.OrderedType) (xs : O.t list) = List.sort O.compare xs
```

`effect` is a keyword since 5.3: rename an identifier called `effect`, or write `\#effect`.

## Standard library worth reaching for

Before adding a dependency or a helper, check these.

| Need                      | Use                                                                                       | Since |
| ------------------------- | ----------------------------------------------------------------------------------------- | ----- |
| Read a whole file         | `In_channel.with_open_text path In_channel.input_all`                                     | 4.14  |
| Growable array            | `Dynarray`                                                                                | 5.2   |
| Priority queue            | `Pqueue.MakeMin` / `MakeMax`                                                              | 5.4   |
| Chain `result`s           | `Result.Syntax` (`let*`, `let+`, `and*`)                                                  | 5.4   |
| Chain `option`s           | `Option.Syntax`                                                                           | 5.5   |
| Substring search, replace | `String.includes ~affix`, `String.replace_all ~sub ~by`                                   | 5.5   |
| Split on a string         | `String.split_first ~sep`, `String.split_all ~sep` (`split_on_char` still takes a `char`) | 5.5   |
| Slice without exceptions  | `String.take_first`, `drop_first`, `cut_first`, and `_last` / `_while` variants           | 5.5   |
| "Did you mean…?"          | `String.edit_distance`, `String.spellcheck`                                               | 5.4   |
| Explicit equality         | `Repr.phys_equal`, `Repr.equal`, instead of `==` and `=`                                  | 5.4   |

`let*` is the closest thing to `await` or an early return on error. It stops at the first `Error`:

```ocaml
let parse_int s =
  match int_of_string_opt s with
  | Some n -> Ok n
  | None -> Error (Printf.sprintf "not a number: %S" s)

let add a b =
  let open Result.Syntax in
  let* x = parse_int a in
  let* y = parse_int b in
  Ok (x + y)
```

Before 5.4, define it once: `let ( let* ) = Result.bind`.

```ocaml
module Q = Pqueue.MakeMin (Int)

let smallest xs =
  let q = Q.create () in
  List.iter (Q.add q) xs;
  Q.pop_min q
```

```ocaml
let pairs = String.split_all ~sep:", " "a=1, b=2" |> List.filter_map (String.split_first ~sep:"=")
let clean = String.replace_all ~sub:"\r\n" ~by:"\n" "one\r\ntwo"
```

`List.map` and `List.init` no longer overflow the stack on long lists since 5.1. Use `[@tail_mod_cons]` (4.14) to get the same for your own function when the recursive call sits directly under a constructor:

```ocaml
let[@tail_mod_cons] rec double = function
  | [] -> []
  | x :: xs -> (2 * x) :: double xs
```

## Upgrade traps

| To  | What changes                                                                                                                                   |
| --- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| 5.0 | Deprecated `Stdlib` aliases removed (`String.lowercase`, `Stream`, `Pervasives`, …); `Stream` and `Genlex` move to the `camlp-streams` package |
| 5.3 | `effect` becomes a keyword                                                                                                                     |
| 5.4 | `List.sort_uniq` keeps the first of equal elements; `List.take`/`drop` accept negative counts instead of raising                               |
| 5.5 | `type t = external "name"` for distinct external types; abstract types of the current module are no longer assumed distinct                    |

Steps: upgrade within the current `lang dune` first, build with the new compiler in a separate switch, fix errors, then warnings, then run the tests. ppx and `compiler-libs` tools are usually what blocks an upgrade: check that they support the compiler with `opam install --dry-run`.

## Dependencies

Follow what the repository already uses: a `_opam/` directory or `*.opam.locked` means opam; `dune.lock/` or `(pkg enabled)` means Dune.

**opam**, the default in the official tutorials:

```sh
opam switch create . --deps-only --with-test   # picks a compiler that fits dune-project
opam install . --deps-only --with-test --with-doc --with-dev-setup
opam exec -- dune build
```

**Dune package management** needs no switch: Dune reads `depends` from `dune-project`, then fetches and builds the compiler and packages. For a JS developer it is the closest to npm.

```
; dune-workspace  (not dune-project)
(lang dune 3.24)   ; or the version in your dune-project
(pkg enabled)
```

```sh
dune build            # solves, fetches, and builds dependencies, then the project
dune pkg lock         # writes dune.lock/ : commit it for reproducible builds
dune show depexts     # system packages to install yourself
```

- Without `dune.lock/`, Dune picks versions itself. Rerun `dune pkg lock` to update them.
- `dune tools exec ocamlformat` runs developer tools without a switch, but the command group is documented as experimental.
- Libraries still go in `(libraries …)` as well as `depends`.

## Dune behaviour that changed

- `(lang dune 3.23)` and later sandbox user rules by default: a rule that reads an undeclared file now fails. Add the file to `(deps …)` rather than turning the sandbox off.
- `dune test path/to/test_foo.ml` runs one test from a `tests` stanza (3.22).
- `dune promote` accepts a directory and promotes everything under it (3.23).
- `(using coq …)` is gone; use `(using rocq …)` (3.24).

## CI

```yaml
steps:
  - uses: actions/checkout@v4
  - uses: ocaml/setup-ocaml@v3
    with:
      ocaml-compiler: 5 # newest 5.x
  - run: opam install . --deps-only --with-test
  - run: opam exec -- dune build
  - run: opam exec -- dune runtest
```

Libraries usually add `4.14` to a matrix. With Dune package management, use [`ocaml-dune/setup-dune@v2`](https://github.com/ocaml-dune/setup-dune) instead; it uses a nightly Dune unless you set `version`.
