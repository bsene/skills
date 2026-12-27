---
model: claude-haiku-5-5
tags: [rest-api-design]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill, Write]
append_system_prompt: "If the rest-api-design skill is available, load it with the Skill tool before you answer."
---

Our API should call customers back when an order changes. Current draft, inside the `PATCH /orders/:id` handler:

```ts
await db.orders.update(id, changes);
for (const hook of await db.hooks.forCustomer(order.customerId)) {
  await fetch(hook.url, { method: "POST", body: JSON.stringify(order) });
}
res.json(order);
```

Customers type in `hook.url` themselves. What should we change before launch?
