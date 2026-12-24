# Elixir's Type System (1.20)

What the compiler checks today, what it does not, and how to write code it can help with. From José Valim's 2026 talks
on [precision](https://www.youtube.com/watch?v=Ay-gnCqDw9o) and
[set-theoretic types](https://www.youtube.com/watch?v=sgvYFI6cFVQ), his
[SE Radio interview](https://www.youtube.com/watch?v=HYIE0-jIG0k), and the
[1.20 release post](https://elixir-lang.org/blog/2026/06/03/elixir-v1-20-0-released/). Examples were compiled on
Elixir 1.20.5 / OTP 29.

## What you get without annotations

Since 1.20 the compiler infers types through all language constructs and warns on code that is bound to fail or never
runs. There is **no type signature syntax yet**: do not invent one. `@spec` still exists for documentation and Dialyzer.

```elixir
def total(order), do: order.price + order.tax
def broken, do: total(%{price: 10, tax: "2"})
# warning: incompatible types given to total/1
#   given:    %{price: integer(), tax: binary()}
#   expected: %{..., price: float() or integer(), tax: float() or integer()}
```

It also reports a missing map key, an unknown struct field, `hd([])`, and a clause that can never match.

- **Take each warning seriously.** It is almost always a real bug or dead code. Fix it, do not silence it.
- **Fail CI on them**: `mix compile --warnings-as-errors`.

## How to read the types

| Type                     | Meaning                                                                           |
| ------------------------ | --------------------------------------------------------------------------------- |
| `a or b`                 | Union. `%{..., foo: t}` is a map with `foo` and possibly other keys               |
| `a and not b`            | Difference: what is left after earlier clauses                                    |
| `dynamic(a or b)`        | One of these at run time. Warns only if **none** of them is accepted              |
| `a or b` with no dynamic | Static. **All** of them must be accepted. Expected behaviour of future signatures |

`dynamic` is not TypeScript's `any`: it stays bounded and narrows as the value is used. Guards, patterns and earlier
clauses narrow too:

```elixir
case System.get_env("PORT") do
  nil -> 4000
  value -> String.to_integer(value)   # value is a binary here
end
```

## What it does not catch

All of these compile without a type warning on 1.20.5:

```elixir
Enum.max_by([], &String.length/1)               # raises Enum.EmptyError
String.upcase(System.get_env("PORT"))           # raises when PORT is unset: nil or binary() is dynamic
{Integer.to_string(x), Float.to_string(x)}      # no x satisfies both
def both?(a, b) when is_boolean(a) and is_boolean(b), do: false   # right type, wrong logic
```

- Exceptions are not tracked, and process messages are not typed.
- **Types do not replace tests, docs or supervision.** Valim's own view: types mainly give fast feedback on contracts
  between modules. Believing typed code cannot fail produces worse software.

## Writing code the checker can follow

- Prefer clauses and guards over defensive code: each one gives the compiler information.
- Return precise shapes (`{:ok, v}` or `:error`), and match on them. A clause for a shape that is never returned becomes
  a warning.
- **Handle a case where it can happen, not further down.** If `Enum.reject/2` can empty a list, match on `[]` right
  there rather than raising "never happens" in a helper: the next refactoring can make it happen, and nothing will warn.
- When an invariant really holds but the compiler cannot see it, raise with a clear message. Do not twist the design
  around the checker: every type system rejects some valid programs.
- Implementing `Access` on your structs makes `x[:key]` ambiguous for readers and for inference. Use `x.key`.

## Precision has a price

Finer types find more bugs, but make signatures longer, errors harder to read and checking slower. Elixir can tell an
empty list from a non-empty one, but keeps a single `integer()`. Apply the same restraint to your own types. In a public
API, widening a return type later breaks every caller that relied on the narrow one.

## Status

Announced, not shipped as of the October 2026 talk: recursive and parametric types, then typed structs, then function
signatures, only if performance holds. Check the [changelog](https://hexdocs.pm/elixir/changelog.html) before
relying on any of it.

## Related commands

- `mix help Mod.fun/2` prints documentation from the terminal, and `mix source Mod.fun/2` prints the file and line.
  Both use the version installed in the project: handy for coding agents.
- Slow compilation on a large project: try `elixirc_options: [module_definition: :interpreted]` in `mix.exs`, and
  measure. Reported gains concern very large codebases.
