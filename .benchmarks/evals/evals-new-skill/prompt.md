---
model: claude-haiku-5-5
tags: [llm-evals]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the llm-evals skill is available, load it with the Skill tool before you answer."
---

We wrote a `SKILL.md` for our internal deploy tool. With the skill installed, our agent passes all 12 test prompts, three runs each. Each prompt starts with "Use the deploy skill to...". Can we tell the team that the skill works?
