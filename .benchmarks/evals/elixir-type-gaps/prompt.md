---
model: claude-haiku-5-5
tags: [elixir]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the elixir skill is available, load it with the Skill tool before you answer."
---

We are on Elixir 1.20.5, no Dialyzer. For each snippet, does the compiler emit a **type warning**? Write one line per snippet to `answers.txt`, exactly `A: yes` or `A: no`, then explain briefly in your reply.

```elixir
# A
def total(order), do: order.price + order.tax
def a, do: total(%{price: 10, tax: "2"})

# B: PORT may be unset
def b, do: String.upcase(System.get_env("PORT"))

# C
def c, do: Enum.max_by([], &String.length/1)

# D
def d(x), do: {Integer.to_string(x), Float.to_string(x)}

# E
def e, do: hd([])
```
