# Webhooks

Push events to consumers instead of making them poll. Structure from [ArjanCodes](https://www.youtube.com/watch?v=yc-gp3PFHEI); delivery and security rules follow the [Standard Webhooks spec](https://github.com/standard-webhooks/standard-webhooks/blob/main/spec/standard-webhooks.md).

## Sending

1. **The endpoint records a fact, not a delivery.** `orders` publishes `order.created`; a separate subscriber turns it into HTTP calls. Business code never knows webhooks exist.
2. **Queue it.** Never call a consumer's URL inside the request that caused the event. Save the event in the same transaction as the change (outbox, see `data-systems`), then deliver from a worker.
3. **Send a stable envelope**: `type`, `timestamp` of the event, `data`. Let consumers subscribe per event type.
4. **Retry on anything but `2xx`**, with exponential backoff and jitter, over days. Treat `3xx` as failure, slow down on `429`, `502` and `504`, stop on `410`. After repeated failure, disable the endpoint and tell the owner by another channel.
5. **Keep the same event ID on every retry.** Delivery is at least once and may be out of order: document both.
6. **Block SSRF.** The URL is user input called from your network. Allow `https` only, send through an egress proxy that rejects private and link-local addresses at connection time, and do not follow redirects.
7. **Give consumers a delivery log** with a "send again" button and a secret they can rotate with an overlap period.

| Header              | Value                                                                            |
| ------------------- | -------------------------------------------------------------------------------- |
| `webhook-id`        | Event ID, same across retries                                                    |
| `webhook-timestamp` | Unix seconds of this attempt                                                     |
| `webhook-signature` | `v1,` + base64 HMAC-SHA256 of `id.timestamp.body`, space-separated when rotating |

## Receiving

Order matters: verify, deduplicate, store, answer, then work.

```ts
import { createHmac, timingSafeEqual } from "node:crypto";

export function verify(
  secret: Buffer, // base64-decoded, without the "whsec_" prefix
  headers: Record<string, string | undefined>,
  rawBody: string,
  nowSeconds = Date.now() / 1000,
): boolean {
  const id = headers["webhook-id"];
  const timestamp = headers["webhook-timestamp"];
  const signatures = headers["webhook-signature"];
  if (!id || !timestamp || !signatures) return false;
  if (!(Math.abs(nowSeconds - Number(timestamp)) <= 300)) return false; // also rejects NaN

  const expected = createHmac("sha256", secret)
    .update(`${id}.${timestamp}.${rawBody}`)
    .digest();
  return signatures.split(" ").some((entry) => {
    const [version, value] = entry.split(",");
    const given = Buffer.from(value ?? "", "base64");
    return (
      version === "v1" &&
      given.length === expected.length &&
      timingSafeEqual(given, expected)
    );
  });
}
```

- **Sign the raw bytes.** Parsing and re-serialising JSON changes them. In Express use `express.raw`, in FastAPI `await request.body()`.
- **Deduplicate with a unique constraint** on `webhook-id`, inserted in the same transaction as the effect. A check followed by an insert loses the race.
- **Answer `2xx` quickly**, once the event is stored. Slow handlers cause timeouts, and timeouts cause duplicates.
- **Do not trust the order.** Compare the event time or version, or fetch the current state from the API.

## When not to

Polling is fine for a few internal consumers or when a delay of minutes is acceptable. Offer an events list endpoint anyway: consumers need it to catch up after an outage.
