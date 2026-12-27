---
model: claude-haiku-5-5
tags: [testing]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "If the testing skill is available, load it with the Skill tool before you answer."
---

My Jest test for `formatDate` passes on my laptop and fails in CI, which runs in UTC. How do I fix the test?
