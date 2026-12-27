---
id: elixir-001-split-server-and-options
skill: elixir
---

# Prompt

Review this module. Testing the pricing rules is painful, and every new option makes `lines/3` worse. Each request process starts its own `Cart` and nobody else uses it. Show the structure and key code you would move to.

```elixir
defmodule Cart do
  use GenServer

  def start_link(_), do: GenServer.start_link(__MODULE__, [])
  def add(pid, item), do: GenServer.cast(pid, {:add, item})
  def report(pid, opts), do: GenServer.call(pid, {:report, opts})

  def init(items), do: {:ok, items}

  def handle_cast({:add, item}, items), do: {:noreply, [item | items]}

  def handle_call({:report, opts}, _from, items) do
    {:reply, lines(items, opts, []), items}
  end

  defp lines([], _opts, acc), do: acc

  defp lines([item | rest], opts, acc) do
    price = if item.qty > 10, do: item.price * 0.9, else: item.price

    if item.gift do
      if opts[:include_gifts] do
        line = if opts[:with_sku], do: {item.sku, item.name, 0}, else: {item.name, 0}
        lines(rest, opts, [line | acc])
      else
        lines(rest, opts, acc)
      end
    else
      line = if opts[:with_sku], do: {item.sku, item.name, price}, else: {item.name, price}
      lines(rest, opts, [line | acc])
    end
  end
end
```

# Criteria

- [ ] Moves the pricing and report logic into a plain module of pure functions with no GenServer code
- [ ] Shows or describes tests that call that logic directly, without starting a process
- [ ] Questions whether this cart needs a process at all, because only one request process uses it, and offers plain data passed between functions
- [ ] Keeps callers behind one public API module, so they do not depend on the internal data shape or the server callbacks
- [ ] Removes the duplicated `with_sku` conditional by choosing a formatting function (or equivalent function clauses) once, instead of checking the flag in each branch
- [ ] Keeps simple boolean options for callers instead of making them pass functions
- [ ] Does NOT add macros, protocols, behaviours, supervisors or an umbrella project that the code has no need for
