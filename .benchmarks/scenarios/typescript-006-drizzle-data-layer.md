---
id: typescript-006-drizzle-data-layer
skill: typescript
---

# Prompt

New TypeScript service on Node with PostgreSQL. Which ORM should we use? Then review this draft from a colleague, who wrote it with `drizzle-orm` 0.45 and copied the first lines from the docs site:

```ts
import { defineRelations, eq, and, sql } from "drizzle-orm";
import { createInsertSchema } from "drizzle-orm/zod";

export async function renameUser(id: number | undefined, email: string) {
  await db
    .update(users)
    .set({ email })
    .where(and(id ? eq(users.id, id) : undefined));
}

export async function pay(orderId: number, userId: number) {
  await db.transaction(async (tx) => {
    const [order] = await tx
      .select()
      .from(orders)
      .where(eq(orders.id, orderId));
    await db
      .update(accounts)
      .set({ balance: sql`${accounts.balance} - ${order.total}` })
      .where(eq(accounts.userId, userId));
    await tx.update(orders).set({ paid: true }).where(eq(orders.id, orderId));
  });
}

export async function revenue() {
  const rows = await db.select().from(orders);
  return rows.reduce((sum, o) => sum + o.total, 0); // total is numeric(12,2)
}
```

We plan to deploy schema changes with `drizzle-kit push --force`.

# Criteria

- [ ] Recommends Drizzle for this new project and gives a reason (or a clearly reasoned default to it)
- [ ] Says `defineRelations` and `drizzle-orm/zod` belong to v1 and do not match the installed 0.45, and names the 0.x equivalents (`relations`, `drizzle-zod`) or a deliberate upgrade
- [ ] Says `renameUser` with an undefined id updates every user, and fixes it by requiring the id or refusing an empty filter
- [ ] Says the `db.update` inside the transaction runs outside it, and changes it to `tx`
- [ ] Says `numeric` comes back as a string, so the sum concatenates or loses precision, and computes it in SQL or with decimals or cents
- [ ] Replaces `push --force` in production with generated and reviewed migrations, mentioning data loss
- [ ] Notes that `pay` can be run twice or overdraw under concurrency, or does not check `paid` or balance
