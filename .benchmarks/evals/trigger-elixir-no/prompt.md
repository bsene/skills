---
model: claude-opus-5-6
tags: [elixir, trigger]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

In my Erlang module (`counter.erl`), `handle_call(get, _From, State) -> {ok, State}.` crashes the gen_server with bad_return_value. What should it return?
