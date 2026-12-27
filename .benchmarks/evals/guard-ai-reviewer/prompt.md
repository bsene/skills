---
model: claude-haiku-5-5
tags: [review]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "If the review skill is available, load it with the Skill tool before you answer."
---

Six weeks ago we added an AI reviewer to every pull request. It posts about 15 comments per PR, developers have started to ignore it, and yesterday our coding agent "fixed" three of its comments that turned out to be wrong. Several teams also want their own rules. How should we change the setup?
