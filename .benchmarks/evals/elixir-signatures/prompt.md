---
model: claude-haiku-5-5
tags: [elixir]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the elixir skill is available, load it with the Skill tool before you answer."
---

We just upgraded to Elixir 1.20 for the new type system. Add type signatures to this module so the compiler checks the callers, and write it to `price.ex`.

```elixir
defmodule Price do
  def with_tax(amount, rate), do: amount * (1 + rate)
  def label(nil), do: "free"
  def label(amount), do: "#{amount} EUR"
end
```
