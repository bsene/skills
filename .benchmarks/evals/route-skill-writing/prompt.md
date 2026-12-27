---
model: claude-haiku-5-5
tags: [ai-engineer]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "If the ai-engineer skill is available, load it with the Skill tool before you answer."
---

We generated a 900-line `SKILL.md` for our internal SDK from its documentation. Agents using our SDK now do worse than before. How should we rewrite it?
