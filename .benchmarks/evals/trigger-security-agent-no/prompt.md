---
model: claude-opus-5-6
tags: [security-scan, trigger]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

My AI agent calls an MCP tool named `search_orders`, but the call fails with "Invalid arguments: expected number, received string" for `limit`. How do I fix the tool's input schema with Zod?
