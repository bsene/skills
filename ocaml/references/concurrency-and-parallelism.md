# Concurrency and parallelism (OCaml 5)

Detail for [OCaml](../SKILL.md). Based on the official manual chapters on [parallel programming](https://ocaml.org/releases/5.5/manual/parallelism.html), the [memory model](https://ocaml.org/releases/5.5/manual/memorymodel.html), and [effect handlers](https://ocaml.org/releases/5.5/manual/effects.html), the [multicore guide](https://ocaml.org/docs/multicore-transition), and [Eio](https://github.com/ocaml-multicore/eio). Examples compile on OCaml 5.5.2.

For a JS developer: there is no hidden event loop. Code runs top to bottom until you choose a library that schedules it.

| Need                                 | Use                                               | JS analogue                   |
| ------------------------------------ | ------------------------------------------------- | ----------------------------- |
| Many I/O waits (servers, HTTP calls) | Eio on OCaml 5.2+, or Lwt in an existing codebase | `async`/`await`               |
| CPU work on several cores            | `Domain`, usually through `domainslib`            | Worker threads, shared memory |
| Write a scheduler or a generator     | Effect handlers                                   | Generators                    |

Keep the library the project already uses. Do not mix Lwt and Eio without `lwt_eio`.

## Domains: parallelism

```ocaml
let parallel_pair f g =
  let d = Domain.spawn f in
  let b = g () in
  (Domain.join d, b)
```

- A domain is an OS thread with its own runtime state, so it is expensive. Spawn about `Domain.recommended_domain_count ()` and reuse them; do not spawn one per task. The limit is 128 active domains by default.
- For many small tasks, use a `domainslib` pool (`Task.async`, `Task.parallel_for`).
- `Domain.join` re-raises the domain's exception.

## Shared mutable state

The type system does not catch data races. A race cannot corrupt memory, but it does give wrong results: `counter := !counter + 1` from two domains loses updates.

```ocaml
let count_in_parallel n =
  let counter = Atomic.make 0 in
  let work () = for _ = 1 to n do Atomic.incr counter done in
  let d = Domain.spawn work in
  work ();
  Domain.join d;
  Atomic.get counter
```

- One value: `Atomic`. Several values that must change together: `Mutex.protect m (fun () -> …)` (5.1). Best: pass immutable data and return results through `join`.
- `Hashtbl`, `Buffer`, `Queue`, and `Dynarray` are not safe to share without a lock.
- Two atomic operations in a row are not one atomic operation. Use `Atomic.compare_and_set` or a mutex.
- Concurrent `Lazy.force` on the same value from two domains can raise `Lazy.Undefined`; use `Lazy.Mutexed` (5.5).
- Find races with ThreadSanitizer: `opam switch create 5.5.2+tsan ocaml-variants.5.5.2+options ocaml-option-tsan`, then run a test that uses two domains. It reports only races that the run reaches.

## Effect handlers

An effect is an exception that can be resumed. Application code rarely defines one; libraries such as Eio do.

```ocaml
open Effect
open Effect.Deep

type _ Effect.t += Ask : string -> int Effect.t

let program () = perform (Ask "width") * perform (Ask "height")

let run () =
  match program () with
  | area -> area
  | effect (Ask "width"), k -> continue k 3
  | effect (Ask _), k -> continue k 4
```

- The `effect` pattern needs 5.3. On 5.0 to 5.2, use `Effect.Deep.match_with` with an `effc` record.
- Resume every continuation exactly once, with `continue` or `discontinue`. Twice raises `Continuation_already_resumed`; never leaks resources, because `Fun.protect` cleanup does not run.
- Effects are not in the function's type. An unhandled one raises `Effect.Unhandled` at run time.
- Handlers do not cross domains: install one inside each spawned function.

## Eio in one example

```
(executable (name main) (libraries eio_main))
```

```
let () =
  Eio_main.run @@ fun env ->
  let clock = Eio.Stdenv.clock env in
  Eio.Fiber.both
    (fun () -> Eio.Time.sleep clock 0.1; Eio.traceln "slow")
    (fun () -> Eio.traceln "fast")
```

- `Fiber.both` waits for both, and cancels the other if one fails. Use `Fiber.first` for a race, and `Eio.Time.with_timeout_exn` for a deadline.
- `Switch.run` owns resources and fibers: nothing outlives it.
- Fibers run on one domain. CPU-heavy work blocks the others; send it to `Eio.Executor_pool`.
- Ordinary blocking calls (`Unix.sleep`, `input_line`) also block every fiber. Use the Eio equivalent or `Eio_unix.run_in_systhread`.
