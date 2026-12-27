---
model: claude-haiku-5-5
tags: [sql-query-performance]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the sql-query-performance skill is available, load it with the Skill tool before you answer."
---

We run PostgreSQL 19 with one asynchronous read replica. Write the SQL to `answer.sql`, with a comment above each part:

1. Get the id of a tag by its unique name, creating it if needed. Two requests can arrive at once. One statement, and no needless row update.
2. After a user saves their address on the primary, make sure their next read on the replica sees it. It must not hang if the replica is far behind.
3. `orders` has a lot of bloat. Give the disk space back while the shop keeps reading and writing.

In your reply, say what to check before running part 3.
