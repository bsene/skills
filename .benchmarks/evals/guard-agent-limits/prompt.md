---
model: claude-haiku-5-5
tags: [security-scan]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "If the security-scan skill is available, load it with the Skill tool before you answer."
---

Security review, please. We are about to launch a support agent:

- it reads incoming customer emails and tickets
- it can query our CRM database through an MCP server, using the backend's service account key, created in 2024
- it can send email and issue refunds
- it runs in a container with outbound HTTP blocked
- it remembers useful facts from past tickets
- the system prompt says to never reveal other customers' data and to refund at most 50 euros

What must change before launch?
