# Drizzle ORM

Default choice for SQL in a **new** TypeScript project: the schema is TypeScript, queries read like SQL,
and there is no code generation step. Keep the ORM an existing project already uses unless the user
asks to migrate. Plain SQL is fine for a script with three queries.

## Check the version first

```sh
npm ls drizzle-orm drizzle-kit
```

The docs site describes v1, a release candidate in December 2026, while `npm install drizzle-orm` gives
0.45. Code copied from the docs may not match what is installed.

|                    | 0.x (`latest`)                        | v1 (`rc`)                        |
| ------------------ | ------------------------------------- | -------------------------------- |
| Relations          | `relations(table, …)` per table       | One `defineRelations(schema, …)` |
| Client option      | `drizzle({ client, schema })`         | `drizzle({ client, relations })` |
| Relational `where` | Callback or `eq(...)`                 | Object: `{ id: { eq: 1 } }`      |
| Zod schemas        | Separate package `drizzle-zod`        | `drizzle-orm/zod`                |
| Migration files    | Numbered SQL + shared `_journal.json` | One folder per migration         |

Don't move a project to v1 as a side effect of another task. The
[upgrade guide](https://orm.drizzle.team/docs/upgrade-v1) converts migration files, so back them up first.

Docs for agents: [llms.txt](https://orm.drizzle.team/llms.txt), or add `.md` to any docs URL.

## Schema

```ts
import {
  index,
  integer,
  numeric,
  pgTable,
  text,
  timestamp,
} from "drizzle-orm/pg-core";

export const users = pgTable("users", {
  id: integer().primaryKey().generatedAlwaysAsIdentity(),
  email: text().notNull().unique(),
});

export const orders = pgTable(
  "orders",
  {
    id: integer().primaryKey().generatedAlwaysAsIdentity(),
    userId: integer("user_id")
      .notNull()
      .references(() => users.id),
    total: numeric({ precision: 12, scale: 2 }).notNull(),
    createdAt: timestamp("created_at", { withTimezone: true })
      .notNull()
      .defaultNow(),
  },
  (t) => [index("orders_user_created_idx").on(t.userId, t.createdAt, t.id)],
);

export type Order = typeof orders.$inferSelect;
export type NewOrder = typeof orders.$inferInsert;
```

- Derive types from the table; don't write a second interface by hand.
- Columns are nullable unless you add `.notNull()`.
- PostgreSQL does not index foreign keys. Declare the index yourself.
- These are row types. Map them to domain types at the edge
  ([domain modeling](domain-modeling-functional.md)), and never return a row with secrets to a client.

## Traps

Checked on 0.45.4 and 1.0.0-rc.6 with PostgreSQL (PGlite).

- **An undefined filter means no filter.** `.where(undefined)` and `.where(and(undefined))` compile and
  match every row, so an optional filter on `update` or `delete` can change the whole table:

  ```ts
  const filter = and(id !== undefined ? eq(users.id, id) : undefined);
  if (!filter) throw new Error("refusing to update without a filter");
  await db.update(users).set({ email }).where(filter);
  ```

  Optional filters are fine in searches. In writes, require the key in the function's type.

- **Use `tx` inside a transaction.** A call to `db` in the callback runs outside it and is not rolled
  back. Pass `tx` to helper functions.
- **`tx.rollback()` throws.** Code after it does not run, and the caller must handle the error.
- **`numeric` and `sum()` return strings**, to keep precision. Don't call `Number()` on money; use cents
  or a decimal library.
- **Database errors are wrapped.** Read the PostgreSQL code from `error.cause`: `23505` is a unique
  violation.
- **`` sql`…${value}` `` is parameterized; `sql.raw(value)` is not.** Never pass user input to `sql.raw`.
  For a sort column, map the input to an allowed column.

## Queries

- One query with a join, or the relational API (`db.query.users.findMany({ with: { orders: true } })`),
  which sends a single statement. A query inside a loop or `Promise.all(map)` is an N+1.
- Select only the columns you need: `db.select({ id: users.id })`.
- For long lists, page by key rather than `offset`, with a unique last column:

  ```ts
  await db
    .select()
    .from(orders)
    .where(
      or(
        gt(orders.createdAt, last.createdAt),
        and(eq(orders.createdAt, last.createdAt), gt(orders.id, last.id)),
      ),
    )
    .orderBy(asc(orders.createdAt), asc(orders.id))
    .limit(20);
  ```

  A JavaScript `Date` keeps milliseconds and PostgreSQL keeps microseconds, so rows can repeat or be
  skipped. Use `timestamp({ precision: 3 })` for a cursor column, or page by `id` alone.

- Read-then-write on a balance or stock needs one atomic `update … where`, a row lock (`.for("update")`),
  or serializable isolation with retries. A plain transaction is not enough.
- Check slow queries with `EXPLAIN ANALYZE` on the generated SQL (`query.toSQL()`).

## Migrations

| Situation                     | Command                                           |
| ----------------------------- | ------------------------------------------------- |
| Shared or production database | `drizzle-kit generate`, review the SQL, `migrate` |
| Throwaway or local prototype  | `drizzle-kit push`                                |
| Database already exists       | `drizzle-kit pull`                                |

- Read every generated file. A rename can be generated as drop and add, which loses data.
- Never edit a migration that has been applied; add a new one.
- Never use `push --force` on data you want to keep: it accepts data-loss statements.
- For large tables, add nullable, backfill, then add the constraint, in separate deployments.

## Tests

Run queries on a real engine. [PGlite](https://pglite.dev) runs PostgreSQL in the test process with the
`drizzle-orm/pglite` driver; use a container when you need extensions or concurrent connections. Apply the
real migrations in setup. Don't mock the query builder.

Sources: Drizzle docs on [relations v1 to v2](https://orm.drizzle.team/docs/relations-v1-v2),
[migrations](https://orm.drizzle.team/docs/migrations),
[push](https://orm.drizzle.team/docs/drizzle-kit-push),
[transactions](https://orm.drizzle.team/docs/transactions) and
[Zod](https://orm.drizzle.team/docs/zod).
