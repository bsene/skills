---
model: claude-haiku-5-5
tags: [large-scale-refactoring]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the large-scale-refactoring skill is available, load it with the Skill tool before you answer."
---

We asked a coding agent to move our 60-package TypeScript monorepo from Moment.js to Temporal. It said it was done and CI is green, but half the packages still use Moment and others wrap failures in `catch { return null }`. How should we run the rest of this migration?
