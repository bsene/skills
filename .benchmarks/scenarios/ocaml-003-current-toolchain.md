---
id: ocaml-003-current-toolchain
skill: ocaml
---

# Prompt

I'm a TypeScript developer starting a new native OCaml command-line tool this week (December 2026). I have no legacy constraints.

1. Which OCaml version should I use, and can I get an npm-like setup where the project itself fetches the compiler and packages, with a lock file, instead of managing opam switches? Show the files and commands.
2. Write `parse_line`, using only the standard library: it takes a line such as `"width => 42"`, splits it on the string `" => "`, parses the right side as an integer, and returns `(string * int, string) result`. I'd like something that reads like `await` with early return on error.
3. I wrote this to count matches faster on two cores, and the total is sometimes too low. Why, and what is the fix?

```ocaml
let total = ref 0
let work items = List.iter (fun x -> if matches x then total := !total + 1) items
let () =
  let d = Domain.spawn (fun () -> work first_half) in
  work second_half;
  Domain.join d;
  Printf.printf "%d\n" !total
```

# Criteria

- [ ] Response recommends the newest stable OCaml 5 release, and either names 5.5 or later or gives a command or official page to look it up, rather than presenting an older release as the latest
- [ ] Response enables Dune package management with `(pkg enabled)` in `dune-workspace` (not in `dune-project`)
- [ ] Response declares dependencies in `dune-project` and creates the lock directory with `dune pkg lock`
- [ ] Response splits on the multi-character separator with a standard library function that exists (e.g. `String.split_first ~sep`), without a hand-written search loop, `Str`, or a wrong use of `split_on_char`
- [ ] Response uses `let*` on `result`, through `Result.Syntax` or a definition from `Result.bind`
- [ ] Response explains the wrong total as a data race: the read and the write of `total` are separate steps, so updates are lost
- [ ] Response fixes it with `Atomic.incr`/`fetch_and_add`, a mutex, or per-domain counts combined after `Domain.join`
