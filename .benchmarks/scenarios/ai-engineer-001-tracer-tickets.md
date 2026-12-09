---
id: ai-engineer-001-tracer-tickets
skill: ai-engineer
---

# Prompt

We've agreed on a feature for our invoicing app: users can export their invoices to CSV, filtered by date range and status. It's too big for one agent session, so I'll run Claude Code on it over several sessions. Here's my ticket plan; review it and rewrite it so the agent can work through it:

1. Ticket 1: add the export DB queries and repository methods (`src/invoices/repo.ts`)
2. Ticket 2: add the `/invoices/export` API endpoint with all filters
3. Ticket 3: add the export button and filter form in the UI
4. Ticket 4: write tests for everything
5. Ticket 5: the invoice list code is a mess, clean it up when we have time

I plan to run all of it in one long Claude Code conversation so the agent keeps the context.

# Criteria

- [ ] Rejects the layer-per-ticket split (DB / API / UI / tests) and rewrites the tickets as vertical end-to-end slices, each demoable on its own
- [ ] Moves tests into every ticket (red-green within the slice) instead of a trailing "write tests" ticket
- [ ] Moves the cleanup/refactor of the invoice list code before the feature tickets that touch it (prefactor first), not "when we have time"
- [ ] Gives tickets explicit blocking/dependency edges
- [ ] Advises one ticket per fresh session/context (clear between tickets, persist decisions to files) instead of one long conversation
- [ ] Gives acceptance criteria per ticket and keeps file paths out of the ticket bodies
