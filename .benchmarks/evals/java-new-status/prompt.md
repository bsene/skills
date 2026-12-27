---
model: claude-haiku-5-5
tags: [java]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the java skill is available, load it with the Skill tool before you answer."
---

We compile and run on JDK 25 without `--enable-preview`. Which of these can we use? Write one line each to `answers.txt`, exactly `A: yes` or `A: no`, then explain briefly.

- A: `ScopedValue`
- B: `StructuredTaskScope`
- C: `Executors.newVirtualThreadPerTaskExecutor()`
- D: a JSON parser that ships with the JDK
