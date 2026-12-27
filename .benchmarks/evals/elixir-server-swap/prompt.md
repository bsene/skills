---
model: claude-haiku-5-5
tags: [elixir]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "If the elixir skill is available, load it with the Skill tool before you answer."
---

Our `Kv` module used to be a plain library around a map. We put it behind a GenServer and kept the same function signatures, so callers did not change:

```elixir
def new, do: with({:ok, pid} <- GenServer.start_link(Kv.Server, %{}), do: pid)
def lookup(kv, name), do: GenServer.call(kv, {:lookup, name})

def store(kv, name, value) do
  GenServer.cast(kv, {:store, name, value})
  kv
end
```

Since then this audit code never reports a change, and some stored values are missing after a deploy, with no error anywhere. What is going on, and what should we change?

```elixir
before = kv
kv = Kv.store(kv, :plan, "pro")
if Kv.lookup(before, :plan) != Kv.lookup(kv, :plan), do: Audit.log(:plan_changed)
```
