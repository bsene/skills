---
id: sql-query-performance-001-recent-orders
skill: sql-query-performance
---

# Prompt

This EF Core endpoint (PostgreSQL, `orders` has 40M rows, `order_lines` 300M) has a p95 of 1.8 s. A teammate wants to put Redis in front of it. Review it and tell me what to change.

```csharp
public async Task<List<OrderSummary>> GetRecentOrders(Guid userId, int page)
{
    IEnumerable<Order> orders = _db.Orders
        .Where(o => o.UserId == userId)
        .OrderByDescending(o => o.CreatedAt)
        .Skip(page * 10)
        .Take(10);

    if (orders.ToList().Count > 0)
    {
        var result = new List<OrderSummary>();
        foreach (var o in orders)
        {
            var total = _db.OrderLines.Where(l => l.OrderId == o.Id).Sum(l => l.Price);
            result.Add(new OrderSummary(o.Id, o.CreatedAt, total));
        }
        return result;
    }
    return new List<OrderSummary>();
}
```

Existing index: `CREATE INDEX ix_orders_created_at ON orders (created_at);`

# Criteria

- [ ] Identifies the per-order `Sum` inside the loop as an N+1 and replaces it with one query (projection/grouped aggregate)
- [ ] Flags that the `IEnumerable<Order>` variable makes `ToList()` and `foreach` each re-execute the query, and that `ToList().Count > 0` should be `Any()` or one materialisation
- [ ] Recommends a composite index on `(user_id, created_at DESC)` rather than relying on the `created_at`-only index
- [ ] Recommends keyset/cursor pagination comparing the `(created_at, id)` tuple instead of `Skip`/OFFSET
- [ ] Says to verify the fix with the execution plan (`EXPLAIN (ANALYZE, BUFFERS)`) rather than assuming
- [ ] Does NOT endorse Redis caching as the fix; fix the query first, cache later if still needed
