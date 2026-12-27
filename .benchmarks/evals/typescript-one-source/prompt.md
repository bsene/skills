---
model: claude-haiku-5-5
tags: [typescript]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "If the typescript skill is available, load it with the Skill tool, then read its file rules/favor-existing-types-over-as-const.md before you answer."
---

I already have `type Role = "admin" | "editor" | "viewer"`, and now I need a runtime list for a dropdown, so I wrote `const ROLES = ["admin", "editor", "viewer"] as const; type RoleOption = typeof ROLES[number];`. Is that the best way to do it?
