---
model: claude-haiku-5-5
tags: [testing]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "If the testing skill is available, load it with the Skill tool before you answer."
---

Our 10-year-old app has 11% unit test coverage. We want coding agents to write the missing tests overnight and open pull requests. How do we set this up so we do not drown in bad PRs?
